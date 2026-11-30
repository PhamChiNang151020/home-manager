import "package:flutter/material.dart";
import "package:home_manager/core/l10n/strings.dart";
import "package:home_manager/core/theme/app_color_scheme.dart";
import "package:home_manager/core/theme/app_spacing.dart";

/// Avatar 36 with 48 touch. Accent tint + first letter 16 w700.
class AvatarButton extends StatelessWidget {
  const AvatarButton({
    super.key,
    required this.label,
    this.onPressed,
    this.size = 36,
  });

  final String label;
  final VoidCallback? onPressed;
  final double size;

  static const double _letterSize = 16;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final letter = label.trim().isEmpty ? "?" : label.trim()[0].toUpperCase();
    return Semantics(
      button: true,
      label: S.personal,
      child: SizedBox(
        width: AppSpacing.touchMin,
        height: AppSpacing.touchMin,
        child: IconButton(
          onPressed: onPressed,
          padding: EdgeInsets.zero,
          icon: Container(
            width: size,
            height: size,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: colors.accentTint,
            ),
            child: Text(
              letter,
              style: TextStyle(
                fontSize: _letterSize,
                fontWeight: FontWeight.w700,
                color: colors.accent,
                fontFamily: "Nunito",
              ),
            ),
          ),
        ),
      ),
    );
  }
}
