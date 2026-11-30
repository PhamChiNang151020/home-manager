import "dart:math" as math;

import "package:flutter/material.dart";
import "package:flutter_test/flutter_test.dart";
import "package:home_manager/core/l10n/strings.dart";
import "package:home_manager/core/theme/app_color_scheme.dart";
import "package:home_manager/core/theme/app_theme.dart";
import "package:home_manager/features/shell/empty_home_view.dart";

import "../support/shots.dart";

double _luminance(Color c) {
  double channel(double v) {
    final s = v;
    return s <= 0.03928
        ? s / 12.92
        : math.pow((s + 0.055) / 1.055, 2.4) as double;
  }

  return 0.2126 * channel(c.r) + 0.7152 * channel(c.g) + 0.0722 * channel(c.b);
}

double contrast(Color a, Color b) {
  final la = _luminance(a);
  final lb = _luminance(b);
  final hi = math.max(la, lb);
  final lo = math.min(la, lb);
  return (hi + 0.05) / (lo + 0.05);
}

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await loadShotFonts();
  });

  testWidgets("D3 emptyHomeTitle text contrast on bg >= 4.5", (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.build(),
        themeMode: ThemeMode.dark,
        home: Scaffold(
          body: EmptyHomeView(
            email: "qa@example.com",
            onAddHome: () {},
            onSignOut: () {},
            onAcceptCode: (_) async {},
            onAcceptToken: (_) async {},
          ),
        ),
      ),
    );
    await tester.pump();

    final title = tester.widget<Text>(find.text(S.emptyHomeTitle));
    final color = title.style?.color;
    expect(color, isNotNull);
    final colors = AppColorScheme.dark();
    expect(color, colors.textPrimary);
    expect(contrast(color!, colors.bgBase), greaterThanOrEqualTo(4.5));
  });
}
