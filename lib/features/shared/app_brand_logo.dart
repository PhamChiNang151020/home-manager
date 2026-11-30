import "package:flutter/material.dart";
import "package:home_manager/core/l10n/strings.dart";
import "package:home_manager/core/theme/app_color_scheme.dart";

/// Brand mark: accentTint circle + home outline icon.
class AppBrandLogo extends StatelessWidget {
  const AppBrandLogo({super.key, this.size = 44});

  final double size;

  static const double _iconRatio = 40 / 72;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final iconSize = size * _iconRatio;
    return Semantics(
      label: S.appName,
      child: SizedBox(
        width: size,
        height: size,
        child: DecoratedBox(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: colors.accentTint,
          ),
          child: Center(
            child: Icon(
              Icons.home_outlined,
              size: iconSize,
              color: colors.accent,
            ),
          ),
        ),
      ),
    );
  }
}
