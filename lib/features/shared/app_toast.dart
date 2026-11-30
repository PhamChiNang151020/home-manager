import "package:flutter/material.dart";
import "package:home_manager/core/theme/app_color_scheme.dart";
import "package:home_manager/core/theme/app_spacing.dart";

enum AppToastKind { success, destructive, info }

/// Gap above the scaffold bottom chrome when a bottom nav is present.
/// Floating [SnackBar] already clears the nav; only this extra gap is needed.
/// Web (safe-bottom 0): nav top 788 → toast 732–780. iPhone (+34): 698–746.
const _toastGapAboveNav = AppSpacing.sm; // 8

/// Bottom inset when there is no bottom nav (Members, etc.): y 754–802 iPhone.
const _toastBottomWithoutNav = 50.0;

const _toastIconSize = 20.0;
const _toastFontSize = 14.0;
const _toastLineHeight = 20 / 14;
const _toastContentPadY = 14.0;

bool _scaffoldHasBottomNav(BuildContext context) {
  // Prefer the nearest ScaffoldState (body / sheet-under-shell cases).
  final fromOf = Scaffold.maybeOf(context);
  if (fromOf != null && fromOf.widget.bottomNavigationBar != null) {
    return true;
  }

  final ancestor = context.findAncestorWidgetOfExactType<Scaffold>();
  if (ancestor?.bottomNavigationBar != null) return true;

  // Modal sheets / popWithAppToast: walk from the binding root so we still
  // see the shell Scaffold that hosts AppBottomNav under the navigator.
  final root = WidgetsBinding.instance.rootElement;
  if (root == null) return false;

  var hasNav = false;
  void visitor(Element el) {
    if (hasNav) return;
    final widget = el.widget;
    if (widget is Scaffold && widget.bottomNavigationBar != null) {
      hasNav = true;
      return;
    }
    el.visitChildren(visitor);
  }

  root.visitChildren(visitor);
  return hasNav;
}

double _toastBottomMargin(BuildContext context) {
  return _scaffoldHasBottomNav(context)
      ? _toastGapAboveNav
      : _toastBottomWithoutNav;
}

/// Floating toast via the nearest [ScaffoldMessenger].
///
/// Surface [AppColorScheme.toastBg] + border; 1 line = 48, 2 lines = 68.
void showAppToast(
  BuildContext context,
  String message, {
  AppToastKind kind = AppToastKind.success,
  String? actionLabel,
  VoidCallback? onAction,
}) {
  final messenger = ScaffoldMessenger.maybeOf(context);
  if (messenger == null) return;
  _showOn(
    messenger,
    context.appColors,
    message,
    kind,
    bottomMargin: _toastBottomMargin(context),
    actionLabel: actionLabel,
    onAction: onAction,
  );
}

/// Pop the current route, then show a toast on the parent messenger.
void popWithAppToast(
  BuildContext context,
  String message, {
  VoidCallback? then,
  Object? result,
  AppToastKind kind = AppToastKind.success,
  String? actionLabel,
  VoidCallback? onAction,
}) {
  final messenger = ScaffoldMessenger.maybeOf(context);
  final colors = context.appColors;
  final bottomMargin = _toastBottomMargin(context);
  Navigator.pop(context, result);
  then?.call();
  if (messenger == null) return;
  _showOn(
    messenger,
    colors,
    message,
    kind,
    bottomMargin: bottomMargin,
    actionLabel: actionLabel,
    onAction: onAction,
  );
}

void _showOn(
  ScaffoldMessengerState messenger,
  AppColorScheme colors,
  String message,
  AppToastKind kind, {
  required double bottomMargin,
  String? actionLabel,
  VoidCallback? onAction,
}) {
  final icon = switch (kind) {
    AppToastKind.success => Icons.check_circle,
    AppToastKind.destructive => Icons.delete_outline_rounded,
    AppToastKind.info => Icons.info_outline_rounded,
  };
  final iconColor = switch (kind) {
    AppToastKind.success => colors.success,
    AppToastKind.destructive => colors.error,
    AppToastKind.info => colors.info,
  };
  final hasAction = actionLabel != null && onAction != null;

  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Padding(
          padding: EdgeInsets.symmetric(
            vertical: hasAction ? 0 : _toastContentPadY,
          ),
          child: Row(
            crossAxisAlignment:
                hasAction ? CrossAxisAlignment.center : CrossAxisAlignment.start,
            children: [
              Icon(icon, color: iconColor, size: _toastIconSize),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  message,
                  maxLines: hasAction ? 1 : 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: colors.textPrimary,
                    fontWeight: FontWeight.w600,
                    fontSize: _toastFontSize,
                    height: _toastLineHeight,
                    fontFamily: "Nunito",
                  ),
                ),
              ),
              if (hasAction)
                SizedBox(
                  height: AppSpacing.touchMin,
                  child: TextButton(
                    onPressed: () {
                      messenger.hideCurrentSnackBar();
                      onAction();
                    },
                    style: TextButton.styleFrom(
                      foregroundColor: colors.accent,
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      minimumSize: const Size(
                        AppSpacing.touchMin,
                        AppSpacing.touchMin,
                      ),
                    ),
                    child: Text(
                      actionLabel,
                      style: const TextStyle(
                        fontSize: _toastFontSize,
                        height: _toastLineHeight,
                        fontWeight: FontWeight.w700,
                        fontFamily: "Nunito",
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        behavior: SnackBarBehavior.floating,
        elevation: 0,
        duration: Duration(milliseconds: hasAction ? 5000 : 2600),
        backgroundColor: colors.toastBg,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSpacing.inputRadius),
          side: BorderSide(color: colors.border),
        ),
        margin: EdgeInsets.fromLTRB(
          AppSpacing.screenHorizontal,
          0,
          AppSpacing.screenHorizontal,
          bottomMargin,
        ),
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      ),
    );
}
