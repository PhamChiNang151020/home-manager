import "dart:ui" as ui;

import "package:flutter/material.dart";
import "package:flutter/rendering.dart";
import "package:flutter_test/flutter_test.dart";
import "package:home_manager/core/l10n/strings.dart";
import "package:home_manager/core/theme/app_color_scheme.dart";
import "package:home_manager/core/theme/app_theme.dart";
import "package:home_manager/core/theme/mobile_viewport.dart";
import "package:home_manager/features/shared/app_toast.dart";
import "package:home_manager/features/shared/error_view.dart";
import "package:home_manager/features/shell/app_bottom_nav.dart";

import "../support/shots.dart";

Widget _shellFrame({
  required double padTop,
  required double padBottom,
  required Widget body,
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
        child: Scaffold(
          appBar: AppBar(title: const Text(S.overview)),
          body: MobileViewport(child: body),
          bottomNavigationBar: AppBottomNav(
            tabIndex: 0,
            onTabSelected: (_) {},
          ),
        ),
      ),
    ),
  );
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

Rect _toastMaterialRect(WidgetTester tester) {
  return tester.getRect(
    find.descendant(of: find.byType(SnackBar), matching: find.byType(Material)).first,
  );
}

Rect _decoratedNavRect(WidgetTester tester) {
  return tester.getRect(
    find.descendant(
      of: find.byType(AppBottomNav),
      matching: find.byType(DecoratedBox),
    ).first,
  );
}

Rect _pillRect(WidgetTester tester) {
  return tester.getRect(find.byKey(const ValueKey("nav-pill")));
}

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await loadShotFonts();
  });

  group("r2a shell layout (M1 3-tab)", () {
    for (final caseSpec in [
      (name: "iphone", top: 59.0, bottom: 34.0),
      (name: "web", top: 0.0, bottom: 0.0),
    ]) {
      final isWeb = caseSpec.top == 0;

      testWidgets("appbar nav 3 tabs ${caseSpec.name} ±4", (tester) async {
        tester.view.physicalSize = const Size(393, 852);
        tester.view.devicePixelRatio = 1;
        tester.view.padding = FakeViewPadding(
          top: caseSpec.top,
          bottom: caseSpec.bottom,
        );
        tester.view.viewPadding = FakeViewPadding(
          top: caseSpec.top,
          bottom: caseSpec.bottom,
        );
        addTearDown(tester.view.reset);

        await tester.pumpWidget(
          _shellFrame(
            padTop: caseSpec.top,
            padBottom: caseSpec.bottom,
            body: const SizedBox.expand(),
          ),
        );
        await tester.pump();

        final appBarBottom = isWeb ? 56.0 : 115.0;
        final navTop = isWeb ? 788.0 : 754.0;
        final pillY = isWeb ? 796.0 : 762.0;

        final appBar = tester.getRect(find.byType(AppBar));
        expect(appBar.left, closeTo(0, 4));
        expect(appBar.top, closeTo(0, 4));
        expect(appBar.right, closeTo(393, 4));
        expect(appBar.bottom, closeTo(appBarBottom, 4));
        expect(appBar.height, closeTo(56 + caseSpec.top, 4));

        expect(find.text(S.overview), findsWidgets);
        expect(find.text(S.expenses), findsOneWidget);
        expect(find.text(S.settings), findsOneWidget);
        expect(find.byKey(const ValueKey("nav-plus")), findsNothing);
        expect(find.byKey(const ValueKey("nav-badge")), findsNothing);

        final nav = _decoratedNavRect(tester);
        expect(nav.left, closeTo(0, 4));
        expect(nav.top, closeTo(navTop, 4));
        expect(nav.right, closeTo(393, 4));
        expect(nav.bottom, closeTo(852, 4));

        final pill = _pillRect(tester);
        // MVP mockup: pill 60×32 (was R2a 48×28); top shifts slightly with taller pill.
        expect(pill.top, closeTo(pillY, 8));
        expect(pill.width, closeTo(60, 4));
        expect(pill.height, closeTo(32, 4));

        await _maybeShot(tester, "r2a-shell-m1-${caseSpec.name}");
      });

      testWidgets("toast 1 line ${caseSpec.name} ±4", (tester) async {
        tester.view.physicalSize = const Size(393, 852);
        tester.view.devicePixelRatio = 1;
        tester.view.padding = FakeViewPadding(
          top: caseSpec.top,
          bottom: caseSpec.bottom,
        );
        tester.view.viewPadding = FakeViewPadding(
          top: caseSpec.top,
          bottom: caseSpec.bottom,
        );
        addTearDown(tester.view.reset);

        await tester.pumpWidget(
          _shellFrame(
            padTop: caseSpec.top,
            padBottom: caseSpec.bottom,
            body: Builder(
              builder: (context) {
                return Center(
                  child: TextButton(
                    onPressed: () => showAppToast(context, S.toastExpenseAdded),
                    child: const Text("show-toast"),
                  ),
                );
              },
            ),
          ),
        );
        await tester.tap(find.text("show-toast"));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 50));

        final toastTop = isWeb ? 732.0 : 698.0;
        final toastBottom = isWeb ? 780.0 : 746.0;
        final toast = _toastMaterialRect(tester);
        expect(toast.left, closeTo(16, 4));
        expect(toast.right, closeTo(377, 4));
        expect(toast.top, closeTo(toastTop, 4));
        expect(toast.bottom, closeTo(toastBottom, 4));
        expect(toast.height, closeTo(48, 4));

        final snack = tester.widget<SnackBar>(find.byType(SnackBar));
        expect(snack.elevation, 0);
        final colors =
            Theme.of(tester.element(find.byType(SnackBar))).extension<AppColorScheme>()!;
        expect(snack.backgroundColor, colors.toastBg);

        await _maybeShot(tester, "r2a-toast-1-${caseSpec.name}");
      });

      testWidgets("error view standalone ${caseSpec.name} ±4", (tester) async {
        tester.view.physicalSize = const Size(393, 852);
        tester.view.devicePixelRatio = 1;
        tester.view.padding = FakeViewPadding(
          top: caseSpec.top,
          bottom: caseSpec.bottom,
        );
        tester.view.viewPadding = FakeViewPadding(
          top: caseSpec.top,
          bottom: caseSpec.bottom,
        );
        addTearDown(tester.view.reset);

        var retries = 0;
        await tester.pumpWidget(
          _shellFrame(
            padTop: caseSpec.top,
            padBottom: caseSpec.bottom,
            body: ListView(
              padding: const EdgeInsets.fromLTRB(0, 8, 0, 24),
              children: [
                ErrorView(
                  message: S.loadFailedTitle,
                  description: S.loadFailedHint,
                  onRetry: () => retries++,
                ),
              ],
            ),
          ),
        );
        await tester.pump();

        final card = tester.getRect(
          find.descendant(
            of: find.byType(ErrorView),
            matching: find.byType(Material),
          ).first,
        );
        expect(card.left, closeTo(16, 4));
        expect(card.right, closeTo(377, 4));
        expect(card.height, closeTo(234, 4));

        final retry = tester.getRect(find.widgetWithText(OutlinedButton, S.retry));
        expect(retry.height, closeTo(48, 4));
        expect(retry.height, greaterThanOrEqualTo(44));

        await tester.tap(find.text(S.retry));
        await tester.pump();
        expect(retries, 1);

        await _maybeShot(tester, "r2a-error-${caseSpec.name}");
      });
    }
  });
}
