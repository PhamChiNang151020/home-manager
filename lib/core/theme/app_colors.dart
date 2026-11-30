import "package:flutter/material.dart";

abstract final class AppColors {
  static const bgBase = Color(0xFF0E1116);
  static const bgSurface = Color(0xFF171B22);
  static const bgElevated = Color(0xFF1F242D);
  static const surface3 = Color(0xFF272D38);
  static const border = Color(0xFF2E3542);
  static const borderStrong = Color(0xFF6B7689);
  static const divider = Color(0xFF262C36);
  static const textPrimary = Color(0xFFF1F4F8);
  static const textSecondary = Color(0xFFB4BECC);
  static const textMuted = Color(0xFF8F9BAD);
  static const accent = Color(0xFFFB9F5A);
  static const accentFill = Color(0xFFF28C40);
  static const onAccent = Color(0xFF1A0D03);
  static const accentGlow = accent;
  static const success = Color(0xFF5BD08A);
  static const warning = Color(0xFFF2B84B);
  static const error = Color(0xFFFF7A7A);
  static const errorFill = Color(0xFFC9363C);
  static const info = Color(0xFF6CB4F5);
  static const toastBg = Color(0xFF2B313D);

  static Color accentMuted([double opacity = 0.16]) =>
      accent.withValues(alpha: opacity);

  static Color warningMuted([double opacity = 0.14]) =>
      warning.withValues(alpha: opacity);

  static Color get accentTint => accent.withValues(alpha: 0.16);
  static Color get successTint => success.withValues(alpha: 0.14);
  static Color get warningTint => warning.withValues(alpha: 0.14);
  static Color get errorTint => error.withValues(alpha: 0.14);
  static Color get scrim => const Color(0x99000000);
}
