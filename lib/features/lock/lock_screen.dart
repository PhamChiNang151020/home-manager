import "package:flutter/material.dart";
import "package:flutter/services.dart";
import "package:home_manager/core/l10n/strings.dart";
import "package:home_manager/core/state/lock_controller.dart";
import "package:home_manager/core/theme/app_color_scheme.dart";
import "package:home_manager/core/theme/app_spacing.dart";
import "package:home_manager/core/theme/app_theme.dart";
import "package:home_manager/core/theme/mobile_viewport.dart";

const kPinLength = 6;

class LockScreen extends StatefulWidget {
  const LockScreen({super.key, required this.lock});

  final LockController lock;

  static const Key lockIconKey = ValueKey<String>("r0_lock_icon");
  static const Key pinDotsKey = ValueKey<String>("r0_pin_dots");
  static const Key pinErrorKey = ValueKey<String>("r0_pin_error");
  static const Key pinPadKey = ValueKey<String>("r0_pin_pad");

  @override
  State<LockScreen> createState() => _LockScreenState();
}

class _LockScreenState extends State<LockScreen> {
  String _pin = "";
  String? _error;

  static const double _iconCircle = 56;
  static const double _iconGlyph = 28;
  static const double _titleSize = 22;
  static const double _titleHeight = 28 / 22;
  static const double _iconToTitleGap = 16;
  static const double _titleToDotsGap = 24;
  static const double _dotsToErrorGap = 12;
  static const double _errorToPadGap = 32;
  static const double _dotSize = 14;
  static const double _dotGap = 16;
  static const double _errorSlot = 20;
  static const double _errorFont = 14;
  static const double _errorLine = 20 / 14;

  int get _expectedLength => widget.lock.pinLength;

  void _onDigit(String digit) {
    if (_pin.length >= _expectedLength) return;
    final next = _pin + digit;
    setState(() {
      _pin = next;
      _error = null;
    });
    if (next.length == _expectedLength) {
      final ok = widget.lock.unlock(next);
      if (!ok) {
        HapticFeedback.heavyImpact();
        setState(() {
          _error = S.lockWrongPin;
          _pin = "";
        });
      }
    }
  }

  void _onBackspace() {
    if (_pin.isEmpty) return;
    setState(() {
      _pin = _pin.substring(0, _pin.length - 1);
      _error = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final showErrorDots = _error != null && _pin.isEmpty;
    return Scaffold(
      backgroundColor: colors.bgBase,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
            child: MobileViewport(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    key: LockScreen.lockIconKey,
                    width: _iconCircle,
                    height: _iconCircle,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: colors.accentTint,
                      ),
                      child: Icon(
                        Icons.lock_rounded,
                        size: _iconGlyph,
                        color: colors.accent,
                      ),
                    ),
                  ),
                  const SizedBox(height: _iconToTitleGap),
                  Text(
                    S.lockTitle,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: AppFonts.nunito,
                      fontSize: _titleSize,
                      height: _titleHeight,
                      fontWeight: FontWeight.w700,
                      color: colors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: _titleToDotsGap),
                  SizedBox(
                    key: LockScreen.pinDotsKey,
                    height: _dotSize,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(_expectedLength, (i) {
                        final filled = i < _pin.length;
                        final Color fill;
                        final BorderSide? side;
                        if (showErrorDots) {
                          fill = colors.error;
                          side = null;
                        } else if (filled) {
                          fill = colors.accent;
                          side = null;
                        } else {
                          fill = Colors.transparent;
                          side = BorderSide(
                            color: colors.borderStrong,
                            width: 2,
                          );
                        }
                        return Container(
                          margin: EdgeInsets.only(
                            left: i == 0 ? 0 : _dotGap / 2,
                            right: i == _expectedLength - 1 ? 0 : _dotGap / 2,
                          ),
                          width: _dotSize,
                          height: _dotSize,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: fill,
                            border: side == null ? null : Border.fromBorderSide(side),
                          ),
                        );
                      }),
                    ),
                  ),
                  const SizedBox(height: _dotsToErrorGap),
                  SizedBox(
                    key: LockScreen.pinErrorKey,
                    height: _errorSlot,
                    child: Center(
                      child:
                          _error != null
                              ? Text(
                                _error!,
                                style: TextStyle(
                                  fontFamily: AppFonts.nunito,
                                  fontSize: _errorFont,
                                  height: _errorLine,
                                  fontWeight: FontWeight.w600,
                                  color: colors.error,
                                ),
                              )
                              : null,
                    ),
                  ),
                  const SizedBox(height: _errorToPadGap),
                  PinPad(
                    key: LockScreen.pinPadKey,
                    onDigit: _onDigit,
                    onBackspace: _onBackspace,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class PinPad extends StatelessWidget {
  const PinPad({super.key, required this.onDigit, required this.onBackspace});

  final ValueChanged<String> onDigit;
  final VoidCallback onBackspace;

  static const Key backspaceKey = ValueKey<String>("r0_pin_backspace");
  static const double keySize = 88;
  static const double keyHeight = 64;
  static const double gapH = 24;
  static const double gapV = 16;
  static const double keyRadius = 32;
  static const double digitSize = 24;
  static const double digitHeight = 32 / 24;

  Widget _buildKey({required String label, required VoidCallback? onTap}) {
    final key = _PadKey(label: label, onTap: onTap);
    if (label == "backspace") {
      return Semantics(
        button: true,
        label: S.delete,
        excludeSemantics: true,
        child: key,
      );
    }
    return key;
  }

  @override
  Widget build(BuildContext context) {
    const rows = <List<String>>[
      ["1", "2", "3"],
      ["4", "5", "6"],
      ["7", "8", "9"],
      ["", "0", "backspace"],
    ];
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var r = 0; r < rows.length; r++) ...[
          if (r > 0) const SizedBox(height: gapV),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var c = 0; c < rows[r].length; c++) ...[
                if (c > 0) const SizedBox(width: gapH),
                _buildKey(
                  label: rows[r][c],
                  onTap:
                      rows[r][c].isEmpty
                          ? null
                          : rows[r][c] == "backspace"
                          ? onBackspace
                          : () => onDigit(rows[r][c]),
                ),
              ],
            ],
          ),
        ],
      ],
    );
  }
}

class _PadKey extends StatelessWidget {
  const _PadKey({required this.label, required this.onTap});

  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final isBackspace = label == "backspace";
    final isDigit = label.isNotEmpty && !isBackspace;
    final child = Center(
      child:
          label.isEmpty
              ? const SizedBox.shrink()
              : isBackspace
              ? Icon(
                Icons.backspace_outlined,
                key: PinPad.backspaceKey,
                size: PinPad.digitSize,
                color: colors.textPrimary,
              )
              : Text(
                label,
                style: TextStyle(
                  fontFamily: AppFonts.nunito,
                  fontSize: PinPad.digitSize,
                  height: PinPad.digitHeight,
                  fontWeight: FontWeight.w700,
                  color: colors.textPrimary,
                ),
              ),
    );

    if (!isDigit) {
      return SizedBox(
        width: PinPad.keySize,
        height: PinPad.keyHeight,
        child:
            onTap == null
                ? child
                : Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: onTap,
                    borderRadius: BorderRadius.circular(PinPad.keyRadius),
                    child: child,
                  ),
                ),
      );
    }

    return SizedBox(
      width: PinPad.keySize,
      height: PinPad.keyHeight,
      child: Material(
        color: colors.bgSurface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(PinPad.keyRadius),
          side: BorderSide(color: colors.border),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(PinPad.keyRadius),
          child: child,
        ),
      ),
    );
  }
}
