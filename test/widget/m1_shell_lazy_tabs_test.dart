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
import "package:home_manager/features/shell/mvp_tab_pages.dart";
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

const _home = Home(
  id: "h1",
  name: "Nhà Minh & Lan",
  trackingMode: TrackingMode.meter,
  kwhRate: 3500,
  createdBy: "u1",
  myRole: "owner",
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
    when(() => homes.listHomes()).thenAnswer((_) async => [_home]);

    final client = MockSupabaseClient();
    services = AppServices(client);
    session = SessionController(
      auth: _MockAuthService(),
      homesApi: homes,
      invites: invites,
      joinLinks: _QuietJoinLinks(),
    );
    session.user = _user();
    session.homes = [_home];
    session.selected = _home;
    session.loading = false;
  });

  tearDown(() => session.dispose());

  testWidgets("A1: only selected tab widget exists in tree", (tester) async {
    tester.view.physicalSize = const Size(393, 852);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.build(),
        themeMode: ThemeMode.dark,
        home: AppShell(session: session, services: services),
      ),
    );
    await tester.pump();

    expect(find.text(S.overview), findsWidgets);
    expect(find.text(S.expenses), findsOneWidget);
    expect(find.text(S.settings), findsOneWidget);

    expect(find.byType(OverviewTabPage), findsOneWidget);
    expect(find.byType(ExpensesTabPage), findsNothing);
    expect(find.byType(SettingsTabPage), findsNothing);

    await tester.tap(find.text(S.expenses));
    await tester.pump();

    expect(find.byType(OverviewTabPage), findsNothing);
    expect(find.byType(ExpensesTabPage), findsOneWidget);
    expect(find.byType(SettingsTabPage), findsNothing);

    await tester.tap(find.text(S.settings));
    await tester.pump();

    expect(find.byType(OverviewTabPage), findsNothing);
    expect(find.byType(ExpensesTabPage), findsNothing);
    expect(find.byType(SettingsTabPage), findsOneWidget);
  });

  testWidgets("A2: shell has no wallet/notifications/PIN/FCM entry points", (
    tester,
  ) async {
    tester.view.physicalSize = const Size(393, 852);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.build(),
        themeMode: ThemeMode.dark,
        home: AppShell(session: session, services: services),
      ),
    );
    await tester.pump();

    expect(find.byKey(const ValueKey("nav-plus")), findsNothing);
    expect(find.byKey(const ValueKey("nav-badge")), findsNothing);
    expect(find.text(S.dues), findsNothing);
    expect(find.text(S.assets), findsNothing);
    expect(find.text(S.settingsSecurity), findsNothing);
    expect(find.text(S.settingsNotifyTitle), findsNothing);
  });
}
