import "package:flutter/material.dart";
import "package:home_manager/core/l10n/strings.dart";
import "package:home_manager/core/theme/app_color_scheme.dart";
import "package:home_manager/core/theme/app_spacing.dart";
import "package:home_manager/core/theme/app_theme.dart";

/// Invite notice above the sign-in column when a pending `?join=` token is stored.
class JoinInviteBanner extends StatelessWidget {
  const JoinInviteBanner({super.key});

  static const Key bannerKey = ValueKey<String>("join_invite_banner");
  static const double _bannerHeight = 64;
  static const double _iconSize = 20;
  static const double _fontSize = 14;
  static const double _lineHeight = 20 / 14;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return SizedBox(
      key: bannerKey,
      width: double.infinity,
      height: _bannerHeight,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.accentTint,
          borderRadius: BorderRadius.circular(AppSpacing.inputRadius),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.md,
            vertical: 12,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.group_add, size: _iconSize, color: colors.accent),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  S.joinInviteBanner,
                  style: TextStyle(
                    fontFamily: AppFonts.nunito,
                    fontSize: _fontSize,
                    height: _lineHeight,
                    fontWeight: FontWeight.w600,
                    color: colors.textPrimary,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
