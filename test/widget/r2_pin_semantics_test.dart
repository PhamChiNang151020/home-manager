import "package:flutter/material.dart";
import "package:flutter_test/flutter_test.dart";
import "package:home_manager/core/l10n/strings.dart";
import "package:home_manager/core/state/lock_controller.dart";
import "package:home_manager/core/theme/app_theme.dart";
import "package:home_manager/features/lock/lock_screen.dart";
import "package:shared_preferences/shared_preferences.dart";

import "../support/shots.dart";

Widget _frame({required Widget home, double padTop = 0, double padBottom = 0}) {
  return MaterialApp(
    theme: AppTheme.build(),
    themeMode: ThemeMode.dark,
    home: MediaQuery(
      data: MediaQueryData(
        size: const Size(393, 852),
        padding: EdgeInsets.only(top: padTop, bottom: padBottom),
        viewPadding: EdgeInsets.only(top: padTop, bottom: padBottom),
        textScaler: TextScaler.noScaling,
      ),
      child: home,
    ),
  );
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

  for (final caseSpec in [
    (name: "iphone", top: 59.0, bottom: 34.0),
    (name: "web", top: 0.0, bottom: 0.0),
  ]) {
    testWidgets("PIN backspace Semantics ${caseSpec.name}", (tester) async {
      final lock = await _lockWithPin("123456");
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
        _frame(
          home: LockScreen(lock: lock),
          padTop: caseSpec.top,
          padBottom: caseSpec.bottom,
        ),
      );
      await tester.pump();

      expect(find.bySemanticsLabel(S.delete), findsOneWidget);

      await tester.tap(find.text("1"));
      await tester.pump();
      await tester.tap(find.text("2"));
      await tester.pump();

      // Semantics tap deletes one digit (dots go from 2 filled -> 1).
      await tester.tap(find.bySemanticsLabel(S.delete));
      await tester.pump();

      await tester.tap(find.text("2"));
      await tester.pump();
      await tester.tap(find.text("3"));
      await tester.pump();
      await tester.tap(find.text("4"));
      await tester.pump();
      await tester.tap(find.text("5"));
      await tester.pump();
      await tester.tap(find.text("6"));
      await tester.pump();

      expect(lock.isLocked, isFalse);
    });
  }
}
