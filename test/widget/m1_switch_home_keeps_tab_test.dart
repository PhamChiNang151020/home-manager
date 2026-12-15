import "package:flutter/material.dart";
import "package:flutter_test/flutter_test.dart";
import "package:home_manager/core/l10n/strings.dart";
import "package:home_manager/core/models/home.dart";
import "package:home_manager/core/models/tracking_mode.dart";
import "package:home_manager/core/services/app_services.dart";
import "package:home_manager/core/services/auth_service.dart";
import "package:home_manager/core/services/home_service.dart";
import "package:home_manager/core/services/invite_service.dart";
import "package:home_manager/core/services/join_link_store.dart";
import "package:home_manager/core/state/session_controller.dart";
import "package:home_manager/core/theme/app_theme.dart";
import "package:home_manager/features/settings/settings_tab_page.dart";
import "package:home_manager/features/shell/app_shell.dart";
import "package:mocktail/mocktail.dart";
import "package:shared_preferences/shared_preferences.dart";
import "package:supabase_flutter/supabase_flutter.dart";

import "../support/mock_supabase.dart";

class _MockHomeService extends Mock implements HomeService {}

class _MockInviteService extends Mock implements InviteService {}

class _MockAuthService extends Mock implements AuthService {}

class _QuietJoinLinks extends JoinLinkListener {
  @override
  Future<void> start({required Future<void> Function() onCaptured}) async {}

  @override
  Future<void> dispose() async {}
}

const _home1 = Home(
  id: "h1",
  name: "Nhà 1",
  trackingMode: TrackingMode.meter,
  kwhRate: 3500,
  createdBy: "u1",
  myRole: "owner",
  photoDueDay: 15,
  paydayDay: 5,
);

const _home2 = Home(
  id: "h2",
  name: "Nhà 2",
  trackingMode: TrackingMode.invoice,
  kwhRate: 0,
  createdBy: "u1",
  myRole: "member",
  photoDueDay: 15,
  paydayDay: 5,
);

User _user() => User(
  id: "u1",
  appMetadata: const {},
  userMetadata: const {"full_name": "Minh Trần"},
  aud: "authenticated",
  createdAt: "2026-01-01T00:00:00.000Z",
  email: "minh.tran@gmail.com",
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late _MockHomeService homes;
  late _MockInviteService invites;
  late SessionController session;
  late AppServices services;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    registerFallbackValue("");
    homes = _MockHomeService();
    invites = _MockInviteService();
    when(() => homes.listMembers(any())).thenAnswer((_) async => []);
    when(() => homes.acceptPendingInvites()).thenAnswer((_) async => 0);
    when(() => homes.listHomes()).thenAnswer((_) async => [_home1, _home2]);

    final client = MockSupabaseClient();
    services = AppServices(client);
    session = SessionController(
      auth: _MockAuthService(),
      homesApi: homes,
      invites: invites,
      joinLinks: _QuietJoinLinks(),
    );
    session.user = _user();
    session.homes = [_home1, _home2];
    session.selected = _home1;
    session.loading = false;
  });

  tearDown(() => session.dispose());

  testWidgets(
    "A5: switching home keeps Settings tab and reloads members for new home",
    (tester) async {
      tester.view.physicalSize = const Size(393, 852);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.build(),
          themeMode: ThemeMode.dark,
          home: AnimatedBuilder(
            animation: session,
            builder:
                (context, _) =>
                    AppShell(session: session, services: services),
          ),
        ),
      );
      await tester.pump();

      await tester.tap(find.text(S.settings));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      expect(find.byType(SettingsTabPage), findsOneWidget);
      verify(() => homes.listMembers("h1")).called(greaterThanOrEqualTo(1));

      session.selectHome(_home2);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      expect(find.byType(SettingsTabPage), findsOneWidget);
      expect(find.text(_home2.name), findsWidgets);
      verify(() => homes.listMembers("h2")).called(greaterThanOrEqualTo(1));
    },
  );
}
