import "dart:math" as math;
import "dart:ui";

import "package:flutter_test/flutter_test.dart";
import "package:home_manager/core/theme/app_color_scheme.dart";

/// WCAG 2.1 relative luminance.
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

/// Blend [fg] at [alpha] over [bg] (same model as mockup tint layers).
Color _blend(Color fg, Color bg, double alpha) {
  return Color.fromARGB(
    255,
    ((fg.r * alpha + bg.r * (1 - alpha)) * 255).round().clamp(0, 255),
    ((fg.g * alpha + bg.g * (1 - alpha)) * 255).round().clamp(0, 255),
    ((fg.b * alpha + bg.b * (1 - alpha)) * 255).round().clamp(0, 255),
  );
}

const _bodyText = 4.5;
const _ui = 3.0;

void main() {
  final colors = AppColorScheme.dark();

  test("dark tokens: body text >= 4.5 on bg / surface / surface2 / surface3", () {
    final surfaces = {
      "bg": colors.bgBase,
      "surface": colors.bgSurface,
      "surface2": colors.bgElevated,
      "surface3": colors.surface3,
    };
    final texts = {
      "text": colors.textPrimary,
      "text2": colors.textSecondary,
      "text3": colors.textMuted,
      "accent": colors.accent,
      "error": colors.error,
    };
    for (final text in texts.entries) {
      for (final surface in surfaces.entries) {
        // text3 on surface3 is the tightest pair documented (>= 4.5).
        expect(
          contrast(text.value, surface.value),
          greaterThanOrEqualTo(_bodyText),
          reason: "${text.key} on ${surface.key}",
        );
      }
    }
  });

  test("dark tokens: status + info readable on surface", () {
    for (final c in [
      colors.success,
      colors.warning,
      colors.error,
      colors.info,
      colors.accent,
    ]) {
      expect(contrast(c, colors.bgSurface), greaterThanOrEqualTo(_bodyText));
    }
  });

  test("dark tokens: onAccent on accentFill >= 4.5", () {
    expect(
      contrast(colors.onAccent, colors.accentFill),
      greaterThanOrEqualTo(_bodyText),
    );
  });

  test("dark tokens: borderStrong / cats / tint icons >= 3", () {
    expect(contrast(colors.borderStrong, colors.bgBase), greaterThanOrEqualTo(_ui));
    expect(
      contrast(colors.borderStrong, colors.bgSurface),
      greaterThanOrEqualTo(_ui),
    );
    expect(
      contrast(colors.borderStrong, colors.bgElevated),
      greaterThanOrEqualTo(_ui),
    );
    for (final key in ["food", "loan", "health", "tuition", "other"]) {
      expect(
        contrast(colors.categoryColor(key), colors.bgSurface),
        greaterThanOrEqualTo(_ui),
        reason: key,
      );
    }
    final tintedBg = _blend(colors.accent, colors.bgBase, 0.16);
    expect(contrast(colors.accent, tintedBg), greaterThanOrEqualTo(_ui));
  });

  test("dark tokens: toast text readable on toastBg", () {
    expect(
      contrast(colors.textPrimary, colors.toastBg),
      greaterThanOrEqualTo(_bodyText),
    );
    expect(contrast(colors.accent, colors.toastBg), greaterThanOrEqualTo(_bodyText));
  });

  // D2: restore selected ≥ unselected relation (app_bottom_nav uses
  // accent vs textMuted on surface).
  test("the selected tab label is never fainter than an unselected one", () {
    final selected = contrast(colors.accent, colors.bgSurface);
    final unselected = contrast(colors.textMuted, colors.bgSurface);
    expect(
      selected,
      greaterThanOrEqualTo(unselected),
      reason: "selected tab must not be the faintest item",
    );
  });

  test("category swatches stay distinguishable as graphics", () {
    for (final key in ["food", "loan", "health", "tuition", "other"]) {
      expect(
        contrast(colors.categoryColor(key), colors.bgSurface),
        greaterThanOrEqualTo(_ui),
        reason: key,
      );
    }
  });

  // D3: empty-home / no-home AppBar title must use text on bg (≥4.5), not
  // the old light-theme #0F172A (≈1.06:1 on #0E1116).
  test("empty-home title textPrimary on bg >= 4.5 (not #0F172A)", () {
    const legacyLightText = Color(0xFF0F172A);
    expect(
      contrast(legacyLightText, colors.bgBase),
      lessThan(_bodyText),
      reason: "documents the pre-fix contrast bug",
    );
    expect(
      contrast(colors.textPrimary, colors.bgBase),
      greaterThanOrEqualTo(_bodyText),
    );
  });
}
