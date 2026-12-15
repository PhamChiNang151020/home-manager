import "package:flutter/material.dart";
import "package:flutter_test/flutter_test.dart";
import "package:home_manager/core/l10n/strings.dart";
import "package:home_manager/core/services/app_services.dart";
import "package:home_manager/core/services/auth_service.dart";
import "package:home_manager/core/services/home_service.dart";
import "package:home_manager/core/services/invite_service.dart";
import "package:home_manager/core/services/join_link_store.dart";
import "package:home_manager/core/state/session_controller.dart";
import "package:home_manager/core/theme/app_theme.dart";
import "package:home_manager/features/shell/app_shell.dart";
import "package:home_manager/features/shell/empty_home_view.dart";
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

User _user() => User(
  id: "u1",
  appMetadata: const {},
  userMetadata: const {},
  aud: "authenticated",
  createdAt: "2026-01-01T00:00:00.000Z",
  email: "minh.tran@gmail.com",
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late SessionController session;
  late AppServices services;
  late _MockInviteService invites;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    registerFallbackValue("");
    final homes = _MockHomeService();
    invites = _MockInviteService();
    when(() => homes.acceptPendingInvites()).thenAnswer((_) async => 0);
    when(() => homes.listHomes()).thenAnswer((_) async => []);

    final client = MockSupabaseClient();
    services = AppServices(client);
    session = SessionController(
      auth: _MockAuthService(),
      homesApi: homes,
      invites: invites,
      joinLinks: _QuietJoinLinks(),
    );
    session.user = _user();
    session.homes = [];
    session.selected = null;
    session.loading = false;
  });

  tearDown(() => session.dispose());

  testWidgets("A3: no home shows mockup 02 empty home", (tester) async {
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

    expect(find.byType(EmptyHomeView), findsOneWidget);
    expect(find.text(EmptyHomeViewState.titleText), findsOneWidget);
    expect(find.text(EmptyHomeViewState.createHomeText), findsOneWidget);
    expect(find.text(EmptyHomeViewState.joinSectionTitle), findsOneWidget);
    expect(find.text(EmptyHomeViewState.scanQrText), findsOneWidget);
    expect(find.text(S.signOut), findsOneWidget);
  });

  testWidgets("A3: bad invite code shows inline error without crash", (
    tester,
  ) async {
    tester.view.physicalSize = const Size(393, 852);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    when(() => invites.acceptInviteCode(any())).thenThrow(
      Exception("invalid or expired invite code"),
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.build(),
        themeMode: ThemeMode.dark,
        home: AppShell(session: session, services: services),
      ),
    );
    await tester.pump();

    await tester.enterText(find.byType(TextField), "AAAAAA");
    await tester.pump();
    await tester.tap(find.text(S.enterHome));
    await tester.pumpAndSettle();

    expect(find.text(S.inviteCodeInvalid), findsOneWidget);
    expect(find.byType(EmptyHomeView), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
