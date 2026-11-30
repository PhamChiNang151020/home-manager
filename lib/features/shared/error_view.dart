import "package:flutter/material.dart";
import "package:home_manager/core/l10n/strings.dart";
import "package:home_manager/core/theme/app_color_scheme.dart";
import "package:home_manager/core/theme/app_spacing.dart";
import "package:home_manager/features/shared/app_card.dart";

/// Load-error empty: `cloud_off` tint + secondary "Thử lại".
class ErrorView extends StatelessWidget {
  const ErrorView({
    super.key,
    required this.message,
    this.description,
    this.onRetry,
  });

  final String message;
  final String? description;
  final VoidCallback? onRetry;

  static const double _iconRing = 56;
  static const double _iconSize = 28;
  static const double _titleSize = 16;
  static const double _titleHeight = 24 / 16;
  static const double _bodySize = 14;
  static const double _bodyHeight = 20 / 14;
  static const double _retrySize = 16;
  static const double _retryHeight = 24 / 16;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: _iconRing,
            height: _iconRing,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: colors.errorTint,
            ),
            child: Icon(Icons.cloud_off, size: _iconSize, color: colors.error),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            message,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: _titleSize,
              height: _titleHeight,
              fontWeight: FontWeight.w700,
              color: colors.textPrimary,
              fontFamily: "Nunito",
            ),
          ),
          if (description != null) ...[
            const SizedBox(height: AppSpacing.xs),
            Text(
              description!,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: _bodySize,
                height: _bodyHeight,
                fontWeight: FontWeight.w500,
                color: colors.textSecondary,
                fontFamily: "Nunito",
              ),
            ),
          ],
          if (onRetry != null) ...[
            const SizedBox(height: AppSpacing.md),
            SizedBox(
              height: AppSpacing.touchMin,
              width: double.infinity,
              child: OutlinedButton(
                onPressed: onRetry,
                style: OutlinedButton.styleFrom(
                  foregroundColor: colors.accent,
                  side: BorderSide(color: colors.borderStrong),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppSpacing.inputRadius),
                  ),
                ),
                child: Text(
                  S.retry,
                  style: TextStyle(
                    fontSize: _retrySize,
                    height: _retryHeight,
                    fontWeight: FontWeight.w700,
                    color: colors.accent,
                    fontFamily: "Nunito",
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
