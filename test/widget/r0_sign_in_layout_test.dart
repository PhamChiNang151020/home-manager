import "dart:async";
import "dart:ui" as ui;

import "package:flutter/material.dart";
import "package:flutter/rendering.dart";
import "package:flutter_test/flutter_test.dart";
import "package:home_manager/core/domain/join_link.dart";
import "package:home_manager/core/l10n/strings.dart";
import "package:home_manager/core/services/auth_service.dart";
import "package:home_manager/core/theme/app_spacing.dart";
import "package:home_manager/core/theme/app_theme.dart";
import "package:home_manager/features/auth/create_account_page.dart";
import "package:home_manager/features/auth/email_password_sign_in_form.dart";
import "package:home_manager/features/auth/forgot_password_page.dart";
import "package:home_manager/features/auth/join_invite_banner.dart";
import "package:home_manager/features/auth/sign_in_page.dart";
import "package:home_manager/features/shared/app_brand_logo.dart";
import "package:home_manager/features/shared/app_loading.dart";
import "package:shared_preferences/shared_preferences.dart";
import "package:supabase_flutter/supabase_flutter.dart";

import "../support/mock_supabase.dart";
import "../support/shots.dart";

class _TrackingAuth extends AuthService {
  _TrackingAuth() : super(MockSupabaseClient());

  int googleCalls = 0;
  bool throwInvalid = false;

  @override
  Future<void> signInWithGoogle() async {
    googleCalls += 1;
  }

  @override
  Future<AuthResponse> signInWithPassword({
    required String email,
    required String password,
  }) async {
    if (throwInvalid) {
      throw AuthException("Invalid login credentials");
    }
    return AuthResponse();
  }
}

class _HangAuth extends AuthService {
  _HangAuth() : super(MockSupabaseClient());

  final Completer<void> _gate = Completer<void>();

  void complete() {
    if (!_gate.isCompleted) _gate.complete();
  }

  @override
  Future<AuthResponse> signInWithPassword({
    required String email,
    required String password,
  }) async {
    await _gate.future;
    return AuthResponse();
  }
}

Widget _frame({
  required Widget home,
  double padTop = 0,
  double padBottom = 0,
}) {
  return MaterialApp(
    theme: AppTheme.build(),
    themeMode: ThemeMode.dark,
    home: RepaintBoundary(
      key: const ValueKey("shot"),
      child: MediaQuery(
        data: MediaQueryData(
          size: const Size(393, 852),
          padding: EdgeInsets.only(top: padTop, bottom: padBottom),
          viewPadding: EdgeInsets.only(top: padTop, bottom: padBottom),
          textScaler: TextScaler.noScaling,
        ),
        child: home,
      ),
    ),
  );
}

Future<void> _pumpSignIn(
  WidgetTester tester, {
  String? joinToken,
  String? error,
  double padTop = 0,
  double padBottom = 0,
  AuthService? auth,
}) async {
  SharedPreferences.setMockInitialValues({
    if (joinToken != null) JoinLink.prefsKey: joinToken,
  });
  tester.view.physicalSize = const Size(393, 852);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    _frame(
      home: SignInPage(
        authService: auth ?? _TrackingAuth(),
        error: error,
      ),
      padTop: padTop,
      padBottom: padBottom,
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 50));
}

Future<void> _maybeShot(WidgetTester tester, String name) async {
  if (!shouldCaptureShots) return;
  FocusManager.instance.primaryFocus?.unfocus();
  await tester.pump();
  final boundary = tester.renderObject<RenderRepaintBoundary>(
    find.byKey(const ValueKey("shot")),
  );
  final bytes = await tester.runAsync(() async {
    final image = await boundary.toImage(pixelRatio: 1);
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    return data!.buffer.asUint8List();
  });
  writeShotBytes("$name.png", bytes!);
}

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await loadShotFonts();
  });

  group("r0 sign-in A + B", () {
    for (final caseSpec in [
      (name: "iphone", top: 59.0, bottom: 34.0),
      (name: "web", top: 0.0, bottom: 0.0),
    ]) {
      testWidgets(
        "layout ${caseSpec.name}: strings, taps, coords ±4, no overflow",
        (tester) async {
          final auth = _TrackingAuth();
          await _pumpSignIn(
            tester,
            auth: auth,
            padTop: caseSpec.top,
            padBottom: caseSpec.bottom,
          );

          expect(find.text(S.appName), findsOneWidget);
          expect(find.text(S.appTagline), findsOneWidget);
          expect(find.text(S.signInHint), findsOneWidget);
          expect(find.text(S.emailLabel), findsOneWidget);
          expect(find.text(S.passwordLabel), findsOneWidget);
          expect(find.text(S.forgotPassword), findsOneWidget);
          expect(find.text(S.signIn), findsOneWidget);
          expect(find.text(S.orDivider), findsOneWidget);
          expect(find.text(S.signInGoogle), findsOneWidget);
          expect(find.text(S.noAccount), findsOneWidget);
          expect(find.text(S.createAccount), findsOneWidget);

          final theme = Theme.of(tester.element(find.byType(SignInPage)));
          expect(theme.brightness, Brightness.dark);

          final isWeb = caseSpec.top == 0;
          final logoY = isWeb ? 120.0 : 132.5;
          final emailY = isWeb ? 340.0 : 352.5;
          final pwY = isWeb ? 428.0 : 440.5;
          final signInY = isWeb ? 540.0 : 552.5;
          final googleY = isWeb ? 628.0 : 640.5;
          final footerY = isWeb ? 684.0 : 696.5;

          final logo = tester.getRect(find.byType(AppBrandLogo));
          expect(logo.left, closeTo(160.5, 4));
          expect(logo.top, closeTo(logoY, 4));
          expect(logo.width, closeTo(72, 4));
          expect(logo.height, closeTo(72, 4));

          // D1: R1 measured TextField/SizedBox (always 48) so PASS while the
          // painted border was ~20–40. InputDecorator + decoration.constraints
          // can also be 48 while _BorderContainer/CustomPaint stays content-
          // sized — measure the wide CustomPaint (painted outline) instead.
          Rect paintedBorder(Key fieldKey) {
            final paints = find.descendant(
              of: find.byKey(fieldKey),
              matching: find.byType(CustomPaint),
            );
            for (final element in paints.evaluate()) {
              final box = element.renderObject! as RenderBox;
              if (box.hasSize && box.size.width >= 300) {
                final topLeft = box.localToGlobal(Offset.zero);
                return topLeft & box.size;
              }
            }
            fail("No painted border CustomPaint for $fieldKey");
          }

          final email = paintedBorder(EmailPasswordSignInForm.emailFieldKey);
          expect(email.left, closeTo(16, 4));
          expect(email.top, closeTo(emailY, 4));
          expect(email.width, closeTo(361, 4));
          expect(email.height, closeTo(48, 4));

          final password = paintedBorder(
            EmailPasswordSignInForm.passwordFieldKey,
          );
          expect(password.top, closeTo(pwY, 4));
          expect(password.height, closeTo(48, 4));

          final forgot = tester.getRect(
            find.byKey(EmailPasswordSignInForm.forgotRowKey),
          );
          expect(forgot.height, closeTo(44, 4));
          expect(forgot.width, greaterThanOrEqualTo(48));

          final signIn = tester.getRect(
            find.byKey(EmailPasswordSignInForm.signInButtonKey),
          );
          expect(signIn.left, closeTo(16, 4));
          expect(signIn.top, closeTo(signInY, 4));
          expect(signIn.height, closeTo(48, 4));
          expect(signIn.width, closeTo(361, 4));

          final google = tester.getRect(
            find.byKey(EmailPasswordSignInForm.googleButtonKey),
          );
          expect(google.top, closeTo(googleY, 4));
          expect(google.height, closeTo(48, 4));

          final footer = tester.getRect(
            find.byKey(EmailPasswordSignInForm.footerRowKey),
          );
          expect(footer.top, closeTo(footerY, 4));
          expect(footer.height, closeTo(48, 4));

          final eye = tester.getRect(
            find.byKey(EmailPasswordSignInForm.eyeButtonKey),
          );
          expect(eye.width, greaterThanOrEqualTo(44));
          expect(eye.height, greaterThanOrEqualTo(44));

          await tester.tap(find.text(S.forgotPassword));
          await tester.pumpAndSettle();
          expect(find.byType(ForgotPasswordPage), findsOneWidget);
          Navigator.of(tester.element(find.byType(ForgotPasswordPage))).pop();
          await tester.pumpAndSettle();

          await tester.tap(find.text(S.createAccount));
          await tester.pumpAndSettle();
          expect(find.byType(CreateAccountPage), findsOneWidget);
          Navigator.of(tester.element(find.byType(CreateAccountPage))).pop();
          await tester.pumpAndSettle();

          await tester.tap(
            find.byKey(EmailPasswordSignInForm.googleButtonKey),
          );
          await tester.pump();
          expect(auth.googleCalls, 1);

          await tester.enterText(
            find.byKey(EmailPasswordSignInForm.emailFieldKey),
            "not-an-email",
          );
          await tester.enterText(
            find.byKey(EmailPasswordSignInForm.passwordFieldKey),
            "secret",
          );
          await tester.tap(
            find.byKey(EmailPasswordSignInForm.signInButtonKey),
          );
          await tester.pump();
          expect(find.text(S.errorInvalidEmail), findsOneWidget);

          await _maybeShot(tester, "r0-dang-nhap-${caseSpec.name}");
        },
      );

      testWidgets("banner ${caseSpec.name} coords ±4", (tester) async {
        await _pumpSignIn(
          tester,
          joinToken: "invite-token",
          padTop: caseSpec.top,
          padBottom: caseSpec.bottom,
        );
        final isWeb = caseSpec.top == 0;
        final bannerY = isWeb ? 80.0 : 92.5;
        final logoY = isWeb ? 160.0 : 172.5;
        final banner = tester.getRect(find.byKey(JoinInviteBanner.bannerKey));
        expect(banner.left, closeTo(16, 4));
        expect(banner.top, closeTo(bannerY, 4));
        expect(banner.width, closeTo(361, 4));
        expect(banner.height, closeTo(64, 4));
        expect(find.byIcon(Icons.group_add), findsOneWidget);
        expect(find.text(S.joinInviteBanner), findsOneWidget);

        final logo = tester.getRect(find.byType(AppBrandLogo));
        expect(logo.top, closeTo(logoY, 4));

        await _pumpSignIn(
          tester,
          joinToken: "invite-token",
          error: S.errorGeneric,
          padTop: caseSpec.top,
          padBottom: caseSpec.bottom,
        );
        expect(find.byKey(JoinInviteBanner.bannerKey), findsOneWidget);

        await _maybeShot(tester, "r0-dang-nhap-banner-${caseSpec.name}");
      });
    }

    testWidgets("A3 wrong password shows under password slot", (tester) async {
      final auth = _TrackingAuth()..throwInvalid = true;
      await _pumpSignIn(tester, auth: auth);
      await tester.enterText(
        find.byKey(EmailPasswordSignInForm.emailFieldKey),
        "user@example.com",
      );
      await tester.enterText(
        find.byKey(EmailPasswordSignInForm.passwordFieldKey),
        "wrong",
      );
      await tester.tap(find.byKey(EmailPasswordSignInForm.signInButtonKey));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 20));
      expect(find.text(S.errorInvalidCredentials), findsOneWidget);
    });

    testWidgets("A6 loading disables button and shows spinner copy", (
      tester,
    ) async {
      final auth = _HangAuth();
      await _pumpSignIn(tester, auth: auth);
      await tester.enterText(
        find.byKey(EmailPasswordSignInForm.emailFieldKey),
        "user@example.com",
      );
      await tester.enterText(
        find.byKey(EmailPasswordSignInForm.passwordFieldKey),
        "secret12",
      );
      await tester.tap(find.byKey(EmailPasswordSignInForm.signInButtonKey));
      await tester.pump();
      expect(find.text(S.signInLoading), findsOneWidget);
      final btn = tester.widget<FilledButton>(
        find.byKey(EmailPasswordSignInForm.signInButtonKey),
      );
      expect(btn.onPressed, isNull);
      auth.complete();
      await tester.pump();
    });

    testWidgets("A2 ThemeMode light still yields dark ThemeData", (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.build(),
          themeMode: ThemeMode.light,
          home: const SizedBox.shrink(),
        ),
      );
      final theme = Theme.of(tester.element(find.byType(SizedBox)));
      expect(theme.brightness, Brightness.dark);
    });

    testWidgets("splash B coords web/iphone", (tester) async {
      for (final caseSpec in [
        (name: "web", top: 0.0, bottom: 0.0, logoY: 324.0, spinY: 504.0),
        (name: "iphone", top: 59.0, bottom: 34.0, logoY: 336.5, spinY: 516.5),
      ]) {
        tester.view.physicalSize = const Size(393, 852);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(
          _frame(
            home: const BrandedLoadingScreen(),
            padTop: caseSpec.top,
            padBottom: caseSpec.bottom,
          ),
        );
        await tester.pump();
        final logo = tester.getRect(
          find.byKey(BrandedLoadingScreen.splashLogoKey),
        );
        expect(logo.top, closeTo(caseSpec.logoY, 4));
        expect(logo.width, closeTo(72, 4));
        final spinner = tester.getRect(
          find.byKey(BrandedLoadingScreen.splashSpinnerKey),
        );
        expect(spinner.top, closeTo(caseSpec.spinY, 4));
        expect(spinner.width, closeTo(24, 4));
        await _maybeShot(tester, "r0-splash-${caseSpec.name}");
      }
    });
  });
}
