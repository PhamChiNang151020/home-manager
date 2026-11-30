import "dart:ui" as ui;

import "package:flutter/material.dart";
import "package:flutter/rendering.dart";
import "package:flutter_test/flutter_test.dart";
import "package:home_manager/core/l10n/strings.dart";
import "package:home_manager/core/state/lock_controller.dart";
import "package:home_manager/core/theme/app_theme.dart";
import "package:home_manager/features/lock/lock_screen.dart";
import "package:home_manager/features/lock/setup_pin_page.dart";
import "package:shared_preferences/shared_preferences.dart";

import "../support/shots.dart";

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

Future<LockController> _lockWithPin(String pin) async {
  SharedPreferences.setMockInitialValues({});
  final lock = await LockController.load();
  await lock.enableWithPin(pin);
  lock.lockNow();
  return lock;
}

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await loadShotFonts();
  });

  group("r0 pin A + B", () {
    for (final caseSpec in [
      (name: "iphone", top: 59.0, bottom: 34.0),
      (name: "web", top: 0.0, bottom: 0.0),
    ]) {
      testWidgets("lock ${caseSpec.name} coords ±4 and wrong pin", (
        tester,
      ) async {
        final lock = await _lockWithPin("123456");
        tester.view.physicalSize = const Size(393, 852);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);

        await tester.pumpWidget(
          _frame(
            home: LockScreen(lock: lock),
            padTop: caseSpec.top,
            padBottom: caseSpec.bottom,
          ),
        );
        await tester.pump();

        expect(find.text(S.lockTitle), findsOneWidget);

        final isWeb = caseSpec.top == 0;
        final iconY = isWeb ? 173.0 : 185.5;
        final dotsY = isWeb ? 297.0 : 309.5;
        final padY = isWeb ? 375.0 : 387.5;

        final icon = tester.getRect(find.byKey(LockScreen.lockIconKey));
        expect(icon.left, closeTo(168.5, 4));
        expect(icon.top, closeTo(iconY, 4));
        expect(icon.width, closeTo(56, 4));
        expect(icon.height, closeTo(56, 4));

        final dots = tester.getRect(find.byKey(LockScreen.pinDotsKey));
        expect(dots.top, closeTo(dotsY, 4));
        expect(dots.height, closeTo(14, 4));

        final pad = tester.getRect(find.byKey(LockScreen.pinPadKey));
        expect(pad.top, closeTo(padY, 4));

        // Key "1" at x 40.5 (pad column is full-width; measure the key)
        final key1 = tester.getRect(find.widgetWithText(InkWell, "1"));
        expect(key1.left, closeTo(40.5, 4));
        expect(key1.right, closeTo(128.5, 4));
        expect(key1.width, closeTo(88, 4));
        expect(key1.height, closeTo(64, 4));
        expect(key1.top, closeTo(padY, 4));

        // D4: backspace is Icons.backspace_outlined in 88×64 tap area
        expect(find.byIcon(Icons.backspace_outlined), findsOneWidget);
        final backspaceTap = tester.getRect(
          find.ancestor(
            of: find.byKey(PinPad.backspaceKey),
            matching: find.byType(SizedBox),
          ).first,
        );
        expect(backspaceTap.width, closeTo(88, 4));
        expect(backspaceTap.height, closeTo(64, 4));

        // A7 wrong pin
        for (final d in ["1", "1", "1", "1", "1", "1"]) {
          await tester.tap(find.text(d));
          await tester.pump();
        }
        expect(find.text(S.lockWrongPin), findsOneWidget);
        expect(lock.isLocked, isTrue);

        await _maybeShot(tester, "r0-khoa-pin-sai-${caseSpec.name}");

        for (final d in ["1", "2", "3", "4", "5", "6"]) {
          await tester.tap(find.text(d));
          await tester.pump();
        }
        expect(lock.isLocked, isFalse);
      });

      testWidgets("setup pin ${caseSpec.name} AppBar + mismatch", (
        tester,
      ) async {
        SharedPreferences.setMockInitialValues({});
        final lock = await LockController.load();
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

        final isWeb = caseSpec.top == 0;
        final bodyTitleY = isWeb ? 237.0 : 249.5;
        final padY = isWeb ? 367.0 : 379.5;
        final titleBarY = isWeb ? 14.0 : 73.0;

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.build(),
            themeMode: ThemeMode.dark,
            builder: (context, child) {
              return MediaQuery(
                data: MediaQuery.of(context).copyWith(
                  textScaler: TextScaler.noScaling,
                ),
                child: child ?? const SizedBox.shrink(),
              );
            },
            home: Builder(
              builder: (context) {
                return Scaffold(
                  body: Center(
                    child: TextButton(
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder:
                                (_) => RepaintBoundary(
                                  key: const ValueKey("shot"),
                                  child: SetupPinPage(lock: lock),
                                ),
                          ),
                        );
                      },
                      child: const Text("open-setup"),
                    ),
                  ),
                );
              },
            ),
          ),
        );
        await tester.tap(find.text("open-setup"));
        await tester.pumpAndSettle();

        expect(find.text(S.setupPinTitle), findsWidgets);
        expect(find.byType(AppBar), findsOneWidget);
        expect(find.byType(BackButton), findsOneWidget);

        final back = tester.getRect(find.byType(BackButton));
        expect(back.width, greaterThanOrEqualTo(44));
        expect(back.height, greaterThanOrEqualTo(44));
        // C3: title x ~72 (Material), not 68 from mock image
        final appBarTitle = tester.getRect(
          find.descendant(
            of: find.byType(AppBar),
            matching: find.text(S.setupPinTitle),
          ),
        );
        expect(appBarTitle.left, closeTo(72, 4));
        expect(appBarTitle.top, closeTo(titleBarY, 4));

        final bodyTitle = tester.getRect(
          find.byKey(SetupPinPage.bodyTitleKey),
        );
        expect(bodyTitle.top, closeTo(bodyTitleY, 4));

        final pad = tester.getRect(find.byKey(SetupPinPage.pinPadKey));
        expect(pad.top, closeTo(padY, 4));

        final key1 = tester.getRect(find.widgetWithText(InkWell, "1"));
        expect(key1.left, closeTo(40.5, 4));
        expect(key1.width, closeTo(88, 4));
        expect(key1.height, closeTo(64, 4));

        expect(find.byIcon(Icons.backspace_outlined), findsOneWidget);
        final backspaceTap = tester.getRect(
          find.ancestor(
            of: find.byKey(PinPad.backspaceKey),
            matching: find.byType(SizedBox),
          ).first,
        );
        expect(backspaceTap.width, closeTo(88, 4));
        expect(backspaceTap.height, closeTo(64, 4));

        // A7 mismatch -> step 1 + S.setupPinMismatch
        for (final d in ["1", "2", "3", "4", "5", "6"]) {
          await tester.tap(find.text(d));
          await tester.pump();
        }
        expect(find.text(S.setupPinConfirmTitle), findsOneWidget);
        for (final d in ["6", "5", "4", "3", "2", "1"]) {
          await tester.tap(find.text(d));
          await tester.pump();
        }
        expect(find.text(S.setupPinMismatch), findsOneWidget);
        expect(find.text(S.setupPinTitle), findsWidgets);

        await _maybeShot(tester, "r0-tao-pin-${caseSpec.name}");
      });
    }
  });
}
