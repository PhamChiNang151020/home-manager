import "package:flutter/material.dart";
import "package:flutter_test/flutter_test.dart";
import "package:home_manager/core/l10n/strings.dart";
import "package:home_manager/core/services/auth_service.dart";
import "package:home_manager/core/theme/app_theme.dart";
import "package:home_manager/features/auth/sign_in_page.dart";
import "package:home_manager/features/shared/app_brand_logo.dart";
import "package:shared_preferences/shared_preferences.dart";

import "../support/mock_supabase.dart";
import "../support/shots.dart";

class MockAuthService extends AuthService {
  MockAuthService() : super(MockSupabaseClient());
}

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await loadShotFonts();
  });

  testWidgets("SignInPage shows brand logo and tagline instead of bolt icon", (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(393, 852);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.build(),
        themeMode: ThemeMode.dark,
        home: SignInPage(authService: MockAuthService()),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.byType(AppBrandLogo), findsOneWidget);
    expect(find.byIcon(Icons.bolt), findsNothing);
    expect(find.text(S.appName), findsOneWidget);
    expect(find.text(S.appTagline), findsOneWidget);
    expect(find.text(S.signInGoogle), findsOneWidget);
  });
}
