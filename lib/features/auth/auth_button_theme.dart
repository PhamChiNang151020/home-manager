import "package:flutter/material.dart";
import "package:home_manager/core/theme/app_color_scheme.dart";
import "package:home_manager/core/theme/app_spacing.dart";
import "package:home_manager/core/theme/app_theme.dart";

/// Auth-scoped filled button: 48 height, 16/24 w700, transparent hover/focus.
ButtonStyle authButtonStyle(BuildContext context) {
  final theme = Theme.of(context);
  final colors = context.appColors;
  return theme.filledButtonTheme.style!.copyWith(
    visualDensity: VisualDensity.standard,
    minimumSize: WidgetStateProperty.all(
      const Size.fromHeight(AppSpacing.controlHeight),
    ),
    backgroundColor: WidgetStateProperty.all(colors.accentFill),
    foregroundColor: WidgetStateProperty.all(colors.onAccent),
    textStyle: WidgetStateProperty.all(
      const TextStyle(
        fontFamily: AppFonts.nunito,
        fontSize: 16,
        height: 24 / 16,
        fontWeight: FontWeight.w700,
      ),
    ),
    overlayColor: WidgetStateProperty.resolveWith((states) {
      if (states.contains(WidgetState.pressed)) {
        return null;
      }
      if (states.contains(WidgetState.hovered) ||
          states.contains(WidgetState.focused)) {
        return Colors.transparent;
      }
      return null;
    }),
  );
}

/// Auth-scoped outlined button: surface fill, 16/24 w700.
ButtonStyle authOutlinedButtonStyle(BuildContext context) {
  final theme = Theme.of(context);
  final colors = context.appColors;
  return theme.outlinedButtonTheme.style!.copyWith(
    visualDensity: VisualDensity.standard,
    minimumSize: WidgetStateProperty.all(
      const Size.fromHeight(AppSpacing.controlHeight),
    ),
    backgroundColor: WidgetStateProperty.all(colors.bgSurface),
    foregroundColor: WidgetStateProperty.all(colors.textPrimary),
    side: WidgetStateProperty.all(BorderSide(color: colors.borderStrong)),
    textStyle: WidgetStateProperty.all(
      const TextStyle(
        fontFamily: AppFonts.nunito,
        fontSize: 16,
        height: 24 / 16,
        fontWeight: FontWeight.w700,
      ),
    ),
    overlayColor: WidgetStateProperty.resolveWith((states) {
      if (states.contains(WidgetState.pressed)) {
        return null;
      }
      if (states.contains(WidgetState.hovered) ||
          states.contains(WidgetState.focused)) {
        return Colors.transparent;
      }
      return null;
    }),
  );
}
