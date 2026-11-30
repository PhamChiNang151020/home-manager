import "package:flutter/material.dart";
import "package:home_manager/core/l10n/strings.dart";
import "package:home_manager/core/state/lock_controller.dart";
import "package:home_manager/core/theme/app_color_scheme.dart";
import "package:home_manager/core/theme/app_spacing.dart";
import "package:home_manager/core/theme/app_theme.dart";
import "package:home_manager/core/theme/mobile_viewport.dart";
import "package:home_manager/features/lock/lock_screen.dart";
import "package:home_manager/features/shared/app_toast.dart";

class SetupPinPage extends StatefulWidget {
  const SetupPinPage({
    super.key,
    required this.lock,
    this.changeExisting = false,
  });

  final LockController lock;
  final bool changeExisting;

  static const Key bodyTitleKey = ValueKey<String>("r0_setup_body_title");
  static const Key pinDotsKey = ValueKey<String>("r0_setup_pin_dots");
  static const Key pinErrorKey = ValueKey<String>("r0_setup_pin_error");
  static const Key pinPadKey = ValueKey<String>("r0_setup_pin_pad");

  @override
  State<SetupPinPage> createState() => _SetupPinPageState();
}

class _SetupPinPageState extends State<SetupPinPage> {
  String _first = "";
  String _confirm = "";
  bool _confirming = false;
  String? _error;

  static const double _titleSize = 22;
  static const double _titleHeight = 28 / 22;
  static const double _titleToDotsGap = 24;
  static const double _dotsToErrorGap = 12;
  static const double _errorToPadGap = 32;
  static const double _dotSize = 14;
  static const double _dotGap = 16;
  static const double _errorSlot = 20;
  static const double _errorFont = 14;
  static const double _errorLine = 20 / 14;
  static const double _appBarHeight = 56;

  String get _current => _confirming ? _confirm : _first;

  void _onDigit(String digit) {
    if (_current.length >= kPinLength) return;
    setState(() {
      _error = null;
      if (_confirming) {
        _confirm += digit;
      } else {
        _first += digit;
      }
    });
    final value = _confirming ? _confirm : _first;
    if (value.length < kPinLength) return;

    if (!_confirming) {
      setState(() => _confirming = true);
      return;
    }

    if (_first != _confirm) {
      setState(() {
        _error = S.setupPinMismatch;
        _first = "";
        _confirm = "";
        _confirming = false;
      });
      return;
    }

    _save(_first);
  }

  Future<void> _save(String pin) async {
    if (widget.changeExisting) {
      await widget.lock.changePin(pin);
    } else {
      await widget.lock.enableWithPin(pin);
    }
    if (mounted) {
      popWithAppToast(context, S.toastPinSaved, result: true);
    }
  }

  void _onBackspace() {
    setState(() {
      _error = null;
      if (_confirming) {
        if (_confirm.isEmpty) {
          _confirming = false;
        } else {
          _confirm = _confirm.substring(0, _confirm.length - 1);
        }
      } else if (_first.isNotEmpty) {
        _first = _first.substring(0, _first.length - 1);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final title = _confirming ? S.setupPinConfirmTitle : S.setupPinTitle;
    final showErrorDots = _error != null && _current.isEmpty;
    return Scaffold(
      backgroundColor: colors.bgBase,
      appBar: AppBar(
        toolbarHeight: _appBarHeight,
        backgroundColor: colors.bgBase,
        title: Text(widget.changeExisting ? S.changePin : S.setupPinTitle),
      ),
      body: SafeArea(
        top: false,
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
            child: MobileViewport(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    key: SetupPinPage.bodyTitleKey,
                    title,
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
                    key: SetupPinPage.pinDotsKey,
                    height: _dotSize,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(kPinLength, (i) {
                        final filled = i < _current.length;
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
                            right: i == kPinLength - 1 ? 0 : _dotGap / 2,
                          ),
                          width: _dotSize,
                          height: _dotSize,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: fill,
                            border:
                                side == null ? null : Border.fromBorderSide(side),
                          ),
                        );
                      }),
                    ),
                  ),
                  const SizedBox(height: _dotsToErrorGap),
                  SizedBox(
                    key: SetupPinPage.pinErrorKey,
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
                    key: SetupPinPage.pinPadKey,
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
