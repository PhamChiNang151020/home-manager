import "dart:math" as math;

import "package:flutter/material.dart";
import "package:home_manager/core/l10n/strings.dart";
import "package:home_manager/core/theme/app_color_scheme.dart";
import "package:home_manager/core/theme/app_spacing.dart";
import "package:home_manager/core/theme/app_theme.dart";
import "package:home_manager/features/shared/app_brand_logo.dart";

class AppLoader extends StatefulWidget {
  const AppLoader({
    super.key,
    this.size = 56,
    this.strokeWidth = 2.5,
    this.color,
  });

  const AppLoader.compact({
    super.key,
    this.size = 28,
    this.strokeWidth = 2,
    this.color,
  });

  final double size;
  final double strokeWidth;
  final Color? color;

  @override
  State<AppLoader> createState() => _AppLoaderState();
}

class _AppLoaderState extends State<AppLoader>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final color = widget.color ?? context.appColors.accent;
    final logoSize = widget.size * 0.55;
    return Semantics(
      label: S.appName,
      child: SizedBox(
        width: widget.size,
        height: widget.size,
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            return Stack(
              alignment: Alignment.center,
              children: [
                Transform.rotate(
                  angle: _controller.value * 2 * math.pi,
                  child: CustomPaint(
                    size: Size.square(widget.size),
                    painter: _ArcSpinnerPainter(
                      color: color,
                      strokeWidth: widget.strokeWidth,
                    ),
                  ),
                ),
                child!,
              ],
            );
          },
          child: AppBrandLogo(size: logoSize),
        ),
      ),
    );
  }
}

class _ArcSpinnerPainter extends CustomPainter {
  _ArcSpinnerPainter({required this.color, required this.strokeWidth});

  final Color color;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final inset = strokeWidth / 2;
    final rect = Rect.fromLTWH(
      inset,
      inset,
      size.width - strokeWidth,
      size.height - strokeWidth,
    );
    final paint =
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = strokeWidth
          ..strokeCap = StrokeCap.round;
    canvas.drawArc(rect, -math.pi / 2, math.pi * 1.35, false, paint);
  }

  @override
  bool shouldRepaint(covariant _ArcSpinnerPainter oldDelegate) {
    return oldDelegate.color != color || oldDelegate.strokeWidth != strokeWidth;
  }
}

/// Full-page dim + branded loader. Used by [LoadingOverlay] (first load /
/// restart) and [AppRefreshIndicator] (pull-to-refresh) so both look the same.
class AppLoadingScrim extends StatelessWidget {
  const AppLoadingScrim({super.key, this.message});

  final String? message;

  static const loaderSize = 88.0;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: context.appColors.bgBase.withValues(alpha: 0.72),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const AppLoader(size: loaderSize),
            if (message != null) ...[
              const SizedBox(height: 16),
              Text(
                message!,
                style: TextStyle(color: context.appColors.textSecondary),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class LoadingOverlay extends StatelessWidget {
  const LoadingOverlay({
    super.key,
    required this.loading,
    required this.child,
    this.message,
  });

  final bool loading;
  final Widget child;
  final String? message;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        child,
        if (loading) Positioned.fill(child: AppLoadingScrim(message: message)),
      ],
    );
  }
}

class LoadingScreen extends StatelessWidget {
  const LoadingScreen({super.key, this.message});

  final String? message;

  @override
  Widget build(BuildContext context) {
    return BrandedLoadingScreen(message: message);
  }
}

class BrandedLoadingScreen extends StatelessWidget {
  const BrandedLoadingScreen({super.key, this.message});

  final String? message;

  static const Key splashLogoKey = ValueKey<String>("r0_splash_logo");
  static const Key splashSpinnerKey = ValueKey<String>("r0_splash_spinner");

  static const double _logoSize = 72;
  static const double _titleSize = 28;
  static const double _titleHeight = 36 / 28;
  static const double _taglineSize = 14;
  static const double _taglineHeight = 20 / 14;
  static const double _logoToTitleGap = 16;
  static const double _titleToTaglineGap = 4;
  static const double _taglineToSpinnerGap = 32;
  static const double _spinnerSize = 24;
  static const double _spinnerStroke = 2.5;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Scaffold(
      backgroundColor: colors.bgBase,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(
                  key: splashLogoKey,
                  child: AppBrandLogo(size: _logoSize),
                ),
                const SizedBox(height: _logoToTitleGap),
                Text(
                  S.appName,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: AppFonts.nunito,
                    fontSize: _titleSize,
                    height: _titleHeight,
                    fontWeight: FontWeight.w800,
                    color: colors.textPrimary,
                  ),
                ),
                const SizedBox(height: _titleToTaglineGap),
                Text(
                  S.appTagline,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: AppFonts.nunito,
                    fontSize: _taglineSize,
                    height: _taglineHeight,
                    fontWeight: FontWeight.w600,
                    color: colors.textSecondary,
                  ),
                ),
                const SizedBox(height: _taglineToSpinnerGap),
                SizedBox(
                  key: splashSpinnerKey,
                  width: _spinnerSize,
                  height: _spinnerSize,
                  child: CircularProgressIndicator(
                    strokeWidth: _spinnerStroke,
                    valueColor: AlwaysStoppedAnimation<Color>(colors.accent),
                  ),
                ),
                if (message != null) ...[
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    message!,
                    style: TextStyle(color: colors.textMuted),
                    textAlign: TextAlign.center,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
