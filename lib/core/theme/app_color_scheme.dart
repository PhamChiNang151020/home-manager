import "package:flutter/material.dart";

@immutable
class AppColorScheme extends ThemeExtension<AppColorScheme> {
  const AppColorScheme({
    required this.glass,
    required this.bgBase,
    required this.bgSurface,
    required this.bgElevated,
    required this.border,
    required this.glassFill,
    required this.glassBorder,
    required this.ambientTop,
    required this.ambientBottom,
    required this.textPrimary,
    required this.textSecondary,
    required this.textMuted,
    required this.accent,
    required this.success,
    required this.warning,
    required this.error,
    required this.catFood,
    required this.catLoan,
    required this.catHealth,
    required this.catTuition,
    required this.catOther,
    required this.surface3,
    required this.borderStrong,
    required this.divider,
    required this.accentFill,
    required this.onAccent,
    required this.accentTint,
    required this.successTint,
    required this.warningTint,
    required this.errorTint,
    required this.errorFill,
    required this.info,
    required this.scrim,
    required this.toastBg,
  });

  /// Frosted surfaces + ambient gradient when true.
  final bool glass;

  final Color bgBase;
  final Color bgSurface;
  final Color bgElevated;
  final Color border;
  final Color glassFill;
  final Color glassBorder;
  final Color ambientTop;
  final Color ambientBottom;
  final Color textPrimary;
  final Color textSecondary;
  final Color textMuted;
  final Color accent;
  final Color success;
  final Color warning;
  final Color error;
  final Color catFood;
  final Color catLoan;
  final Color catHealth;
  final Color catTuition;
  final Color catOther;
  final Color surface3;
  final Color borderStrong;
  final Color divider;
  final Color accentFill;
  final Color onAccent;
  final Color accentTint;
  final Color successTint;
  final Color warningTint;
  final Color errorTint;
  final Color errorFill;
  final Color info;
  final Color scrim;
  final Color toastBg;

  Color accentMuted([double opacity = 0.16]) =>
      accent.withValues(alpha: opacity);

  Color warningMuted([double opacity = 0.14]) =>
      warning.withValues(alpha: opacity);

  Color categoryColor(String colorKey) {
    return switch (colorKey) {
      "food" => catFood,
      "loan" => catLoan,
      "health" => catHealth,
      "tuition" => catTuition,
      _ => catOther,
    };
  }

  /// Accent argument is ignored (R0: single dark token set).
  /// Note: Dart forbids mixing optional positional + named; ticket's
  /// `dark([Color? _], {glass})` is expressed as named-only here.
  static AppColorScheme dark({Color? accentIgnored, bool glass = false}) {
    const bg = Color(0xFF0E1116);
    const surface = Color(0xFF171B22);
    const surface2 = Color(0xFF1F242D);
    const borderColor = Color(0xFF2E3542);
    const accentColor = Color(0xFFFB9F5A);
    return AppColorScheme(
      glass: glass,
      bgBase: bg,
      bgSurface: surface,
      bgElevated: surface2,
      border: borderColor,
      glassFill: glass ? surface.withValues(alpha: 0.55) : surface,
      glassBorder: glass ? Colors.white.withValues(alpha: 0.14) : borderColor,
      ambientTop: glass ? Color.lerp(bg, accentColor, 0.22)! : bg,
      ambientBottom: bg,
      textPrimary: const Color(0xFFF1F4F8),
      textSecondary: const Color(0xFFB4BECC),
      textMuted: const Color(0xFF8F9BAD),
      accent: accentColor,
      success: const Color(0xFF5BD08A),
      warning: const Color(0xFFF2B84B),
      error: const Color(0xFFFF7A7A),
      catFood: const Color(0xFFFB923C),
      catLoan: const Color(0xFF38BDF8),
      catHealth: const Color(0xFF34D399),
      catTuition: const Color(0xFFA78BFA),
      catOther: const Color(0xFF94A3B8),
      surface3: const Color(0xFF272D38),
      borderStrong: const Color(0xFF6B7689),
      divider: const Color(0xFF262C36),
      accentFill: const Color(0xFFF28C40),
      onAccent: const Color(0xFF1A0D03),
      accentTint: accentColor.withValues(alpha: 0.16),
      successTint: const Color(0xFF5BD08A).withValues(alpha: 0.14),
      warningTint: const Color(0xFFF2B84B).withValues(alpha: 0.14),
      errorTint: const Color(0xFFFF7A7A).withValues(alpha: 0.14),
      errorFill: const Color(0xFFC9363C),
      info: const Color(0xFF6CB4F5),
      scrim: const Color(0x99000000),
      toastBg: const Color(0xFF2B313D),
    );
  }

  @override
  AppColorScheme copyWith({
    bool? glass,
    Color? bgBase,
    Color? bgSurface,
    Color? bgElevated,
    Color? border,
    Color? glassFill,
    Color? glassBorder,
    Color? ambientTop,
    Color? ambientBottom,
    Color? textPrimary,
    Color? textSecondary,
    Color? textMuted,
    Color? accent,
    Color? success,
    Color? warning,
    Color? error,
    Color? catFood,
    Color? catLoan,
    Color? catHealth,
    Color? catTuition,
    Color? catOther,
    Color? surface3,
    Color? borderStrong,
    Color? divider,
    Color? accentFill,
    Color? onAccent,
    Color? accentTint,
    Color? successTint,
    Color? warningTint,
    Color? errorTint,
    Color? errorFill,
    Color? info,
    Color? scrim,
    Color? toastBg,
  }) {
    return AppColorScheme(
      glass: glass ?? this.glass,
      bgBase: bgBase ?? this.bgBase,
      bgSurface: bgSurface ?? this.bgSurface,
      bgElevated: bgElevated ?? this.bgElevated,
      border: border ?? this.border,
      glassFill: glassFill ?? this.glassFill,
      glassBorder: glassBorder ?? this.glassBorder,
      ambientTop: ambientTop ?? this.ambientTop,
      ambientBottom: ambientBottom ?? this.ambientBottom,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      textMuted: textMuted ?? this.textMuted,
      accent: accent ?? this.accent,
      success: success ?? this.success,
      warning: warning ?? this.warning,
      error: error ?? this.error,
      catFood: catFood ?? this.catFood,
      catLoan: catLoan ?? this.catLoan,
      catHealth: catHealth ?? this.catHealth,
      catTuition: catTuition ?? this.catTuition,
      catOther: catOther ?? this.catOther,
      surface3: surface3 ?? this.surface3,
      borderStrong: borderStrong ?? this.borderStrong,
      divider: divider ?? this.divider,
      accentFill: accentFill ?? this.accentFill,
      onAccent: onAccent ?? this.onAccent,
      accentTint: accentTint ?? this.accentTint,
      successTint: successTint ?? this.successTint,
      warningTint: warningTint ?? this.warningTint,
      errorTint: errorTint ?? this.errorTint,
      errorFill: errorFill ?? this.errorFill,
      info: info ?? this.info,
      scrim: scrim ?? this.scrim,
      toastBg: toastBg ?? this.toastBg,
    );
  }

  @override
  AppColorScheme lerp(AppColorScheme? other, double t) {
    if (other == null) return this;
    return AppColorScheme(
      glass: t < 0.5 ? glass : other.glass,
      bgBase: Color.lerp(bgBase, other.bgBase, t) ?? bgBase,
      bgSurface: Color.lerp(bgSurface, other.bgSurface, t) ?? bgSurface,
      bgElevated: Color.lerp(bgElevated, other.bgElevated, t) ?? bgElevated,
      border: Color.lerp(border, other.border, t) ?? border,
      glassFill: Color.lerp(glassFill, other.glassFill, t) ?? glassFill,
      glassBorder: Color.lerp(glassBorder, other.glassBorder, t) ?? glassBorder,
      ambientTop: Color.lerp(ambientTop, other.ambientTop, t) ?? ambientTop,
      ambientBottom:
          Color.lerp(ambientBottom, other.ambientBottom, t) ?? ambientBottom,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t) ?? textPrimary,
      textSecondary:
          Color.lerp(textSecondary, other.textSecondary, t) ?? textSecondary,
      textMuted: Color.lerp(textMuted, other.textMuted, t) ?? textMuted,
      accent: Color.lerp(accent, other.accent, t) ?? accent,
      success: Color.lerp(success, other.success, t) ?? success,
      warning: Color.lerp(warning, other.warning, t) ?? warning,
      error: Color.lerp(error, other.error, t) ?? error,
      catFood: Color.lerp(catFood, other.catFood, t) ?? catFood,
      catLoan: Color.lerp(catLoan, other.catLoan, t) ?? catLoan,
      catHealth: Color.lerp(catHealth, other.catHealth, t) ?? catHealth,
      catTuition: Color.lerp(catTuition, other.catTuition, t) ?? catTuition,
      catOther: Color.lerp(catOther, other.catOther, t) ?? catOther,
      surface3: Color.lerp(surface3, other.surface3, t) ?? surface3,
      borderStrong: Color.lerp(borderStrong, other.borderStrong, t) ?? borderStrong,
      divider: Color.lerp(divider, other.divider, t) ?? divider,
      accentFill: Color.lerp(accentFill, other.accentFill, t) ?? accentFill,
      onAccent: Color.lerp(onAccent, other.onAccent, t) ?? onAccent,
      accentTint: Color.lerp(accentTint, other.accentTint, t) ?? accentTint,
      successTint: Color.lerp(successTint, other.successTint, t) ?? successTint,
      warningTint: Color.lerp(warningTint, other.warningTint, t) ?? warningTint,
      errorTint: Color.lerp(errorTint, other.errorTint, t) ?? errorTint,
      errorFill: Color.lerp(errorFill, other.errorFill, t) ?? errorFill,
      info: Color.lerp(info, other.info, t) ?? info,
      scrim: Color.lerp(scrim, other.scrim, t) ?? scrim,
      toastBg: Color.lerp(toastBg, other.toastBg, t) ?? toastBg,
    );
  }
}

extension AppColorSchemeContext on BuildContext {
  AppColorScheme get appColors =>
      Theme.of(this).extension<AppColorScheme>() ?? AppColorScheme.dark();
}
