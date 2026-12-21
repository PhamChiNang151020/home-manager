import "package:flutter/material.dart";
import "package:home_manager/core/l10n/strings.dart";
import "package:home_manager/core/theme/app_color_scheme.dart";
import "package:home_manager/core/theme/app_spacing.dart";
import "package:home_manager/core/theme/app_theme.dart";
import "package:home_manager/core/theme/mobile_viewport.dart";
import "package:home_manager/features/shared/app_ambient_background.dart";
import "package:home_manager/features/shared/avatar_button.dart";
import "package:home_manager/features/shell/app_bottom_nav.dart";

class MvpTabHeader extends StatelessWidget {
  const MvpTabHeader({
    super.key,
    required this.title,
    required this.avatarLabel,
    this.subtitle,
    this.onAvatarTap,
  });

  final String title;
  final String avatarLabel;
  final String? subtitle;
  final VoidCallback? onAvatarTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 28,
                    height: 36 / 28,
                    fontWeight: FontWeight.w800,
                    color: colors.textPrimary,
                    fontFamily: AppFonts.nunito,
                  ),
                ),
              ),
              AvatarButton(label: avatarLabel, onPressed: onAvatarTap),
            ],
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 2),
            Text(
              subtitle!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 14,
                height: 20 / 14,
                fontWeight: FontWeight.w500,
                color: colors.textSecondary,
                fontFamily: AppFonts.nunito,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class MvpPushedScaffold extends StatelessWidget {
  const MvpPushedScaffold({
    super.key,
    required this.title,
    required this.body,
    required this.tabIndex,
    this.subtitle,
    this.onTabSelected,
  });

  final String title;
  final String? subtitle;
  final Widget body;
  final int tabIndex;
  final ValueChanged<int>? onTabSelected;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Stack(
      fit: StackFit.expand,
      children: [
        const AppAmbientBackground(),
        Scaffold(
          backgroundColor: Colors.transparent,
          body: SafeArea(
            bottom: false,
            child: MobileViewport(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 4, bottom: 8),
                    child: Row(
                      children: [
                        SizedBox(
                          width: AppSpacing.touchMin,
                          height: AppSpacing.touchMin,
                          child: IconButton(
                            onPressed: () => Navigator.of(context).maybePop(),
                            icon: Icon(
                              Icons.chevron_left_rounded,
                              color: colors.textPrimary,
                            ),
                          ),
                        ),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 22,
                                  height: 28 / 22,
                                  fontWeight: FontWeight.w800,
                                  color: colors.textPrimary,
                                  fontFamily: AppFonts.nunito,
                                ),
                              ),
                              if (subtitle != null)
                                Text(
                                  subtitle!,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 13,
                                    height: 18 / 13,
                                    fontWeight: FontWeight.w500,
                                    color: colors.textSecondary,
                                    fontFamily: AppFonts.nunito,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(child: body),
                ],
              ),
            ),
          ),
          bottomNavigationBar:
              onTabSelected == null
                  ? null
                  : AppBottomNav(
                    tabIndex: tabIndex,
                    onTabSelected: (index) {
                      Navigator.of(context).pop(index);
                    },
                  ),
        ),
      ],
    );
  }
}

class MvpSectionLabel extends StatelessWidget {
  const MvpSectionLabel(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: TextStyle(
        fontSize: 16,
        height: 24 / 16,
        fontWeight: FontWeight.w700,
        color: context.appColors.textPrimary,
        fontFamily: AppFonts.nunito,
      ),
    );
  }
}

class MvpPrimaryButton extends StatelessWidget {
  const MvpPrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
  });

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return SizedBox(
      height: 52,
      width: double.infinity,
      child: FilledButton(
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: colors.accentFill,
          foregroundColor: colors.onAccent,
          disabledBackgroundColor: colors.accentFill.withValues(alpha: 0.4),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSpacing.inputRadius),
          ),
        ),
        child: Text(
          label,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            fontFamily: AppFonts.nunito,
          ),
        ),
      ),
    );
  }
}

class MvpAddFab extends StatelessWidget {
  const MvpAddFab({super.key, required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        FilledButton.icon(
          onPressed: onPressed,
          style: FilledButton.styleFrom(
            backgroundColor: colors.accentFill,
            foregroundColor: colors.onAccent,
            minimumSize: const Size(0, 48),
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            padding: const EdgeInsets.symmetric(horizontal: 18),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(24),
            ),
          ),
          icon: const Icon(Icons.add, size: 22),
          label: Text(
            label,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              fontFamily: AppFonts.nunito,
            ),
          ),
        ),
      ],
    );
  }
}

String mvpAvatarLabel(String? fullName, String? email) {
  final name = fullName?.trim();
  if (name != null && name.isNotEmpty) return name;
  if (email != null && email.isNotEmpty) return email;
  return S.personal;
}
