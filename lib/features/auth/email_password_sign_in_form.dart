import "package:flutter/material.dart";
import "package:flutter_svg/flutter_svg.dart";
import "package:home_manager/core/l10n/strings.dart";
import "package:home_manager/core/services/auth_service.dart";
import "package:home_manager/core/theme/app_color_scheme.dart";
import "package:home_manager/core/theme/app_spacing.dart";
import "package:home_manager/core/theme/app_theme.dart";
import "package:home_manager/features/auth/auth_button_theme.dart";
import "package:supabase_flutter/supabase_flutter.dart";

class EmailPasswordSignInForm extends StatefulWidget {
  const EmailPasswordSignInForm({
    super.key,
    required this.authService,
    required this.onForgotPassword,
    required this.onCreateAccount,
  });

  final AuthService authService;
  final VoidCallback onForgotPassword;
  final VoidCallback onCreateAccount;

  static const Key emailFieldKey = ValueKey<String>("r0_email_field");
  static const Key passwordFieldKey = ValueKey<String>("r0_password_field");
  static const Key signInButtonKey = ValueKey<String>("r0_sign_in_btn");
  static const Key googleButtonKey = ValueKey<String>("r0_google_btn");
  static const Key forgotRowKey = ValueKey<String>("r0_forgot_row");
  static const Key footerRowKey = ValueKey<String>("r0_footer_row");
  static const Key eyeButtonKey = ValueKey<String>("r0_eye_btn");

  @override
  State<EmailPasswordSignInForm> createState() =>
      _EmailPasswordSignInFormState();
}

class _EmailPasswordSignInFormState extends State<EmailPasswordSignInForm> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _emailFocusNode = FocusNode();
  final _passwordFocusNode = FocusNode();

  bool _obscurePassword = true;
  bool _isLoading = false;
  String? _emailError;
  String? _passwordError;

  static const double _labelSize = 12;
  static const double _labelHeight = 16 / 12;
  static const double _errorSize = 12;
  static const double _errorHeight = 16 / 12;
  static const double _linkSize = 14;
  static const double _linkHeight = 20 / 14;
  static const double _orSize = 12;
  static const double _orHeight = 16 / 12;
  static const double _dividerRowHeight = 40;
  static const double _footerGap = 8;
  static const double _googleIconSize = 20;
  static const double _loadingSpinnerSize = 20;
  static const double _loadingSpinnerStroke = 2.5;
  static const double _loadingGap = 8;
  static const double _orPadH = 12;
  static const double _loadingFillAlpha = 0.6;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _emailFocusNode.dispose();
    _passwordFocusNode.dispose();
    super.dispose();
  }

  bool _isValidEmail(String email) {
    return RegExp(r"^[^@]+@[^@]+\.[^@]+$").hasMatch(email);
  }

  Future<void> _handleSignIn() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text;

    setState(() {
      _emailError = null;
      _passwordError = null;
    });

    if (email.isEmpty || password.isEmpty) {
      setState(() {
        if (email.isEmpty) _emailError = S.errorInvalidEmail;
        if (password.isEmpty) _passwordError = S.errorInvalidCredentials;
      });
      return;
    }

    if (!_isValidEmail(email)) {
      setState(() {
        _emailError = S.errorInvalidEmail;
      });
      return;
    }

    FocusManager.instance.primaryFocus?.unfocus();

    setState(() {
      _isLoading = true;
    });

    try {
      await widget.authService.signInWithPassword(
        email: email,
        password: password,
      );
    } on AuthException catch (e) {
      if (!mounted) return;
      setState(() {
        if (e.message.contains("Invalid login credentials") ||
            e.message.contains("invalid_credentials")) {
          _passwordError = S.errorInvalidCredentials;
        } else if (e.message.contains("Email not confirmed")) {
          _passwordError = S.errorGeneric;
        } else if (e.message.contains("rate_limit") ||
            e.message.contains("over_request_rate_limit")) {
          _passwordError = S.errorRateLimit;
        } else {
          _passwordError = S.errorGeneric;
        }
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _passwordError = S.errorNetwork;
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        _buildEmailField(colors),
        _buildPasswordField(colors),
        SizedBox(
          key: EmailPasswordSignInForm.forgotRowKey,
          height: AppSpacing.minTap,
          child: Align(
            alignment: Alignment.centerRight,
            child: _buildForgotPasswordButton(colors),
          ),
        ),
        FilledButton(
          key: EmailPasswordSignInForm.signInButtonKey,
          onPressed: _isLoading ? null : _handleSignIn,
          style:
              _isLoading
                  ? authButtonStyle(context).copyWith(
                    backgroundColor: WidgetStateProperty.all(
                      colors.accentFill.withValues(alpha: _loadingFillAlpha),
                    ),
                    foregroundColor: WidgetStateProperty.all(colors.onAccent),
                  )
                  : authButtonStyle(context),
          child:
              _isLoading
                  ? Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SizedBox(
                        width: _loadingSpinnerSize,
                        height: _loadingSpinnerSize,
                        child: CircularProgressIndicator(
                          strokeWidth: _loadingSpinnerStroke,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            colors.onAccent,
                          ),
                        ),
                      ),
                      const SizedBox(width: _loadingGap),
                      Text(
                        S.signInLoading,
                        style: TextStyle(
                          fontFamily: AppFonts.nunito,
                          fontSize: 16,
                          height: 24 / 16,
                          fontWeight: FontWeight.w700,
                          color: colors.onAccent,
                        ),
                      ),
                    ],
                  )
                  : const Text(S.signIn),
        ),
        SizedBox(
          height: _dividerRowHeight,
          child: Center(child: _buildDivider(colors)),
        ),
        _buildGoogleButton(colors),
        const SizedBox(height: _footerGap),
        SizedBox(
          key: EmailPasswordSignInForm.footerRowKey,
          height: AppSpacing.controlHeight,
          child: Center(child: _buildCreateAccountFooter(colors)),
        ),
      ],
    );
  }

  Widget _buildEmailField(AppColorScheme colors) {
    final hasError = _emailError != null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          S.emailLabel,
          style: TextStyle(
            fontFamily: AppFonts.nunito,
            fontSize: _labelSize,
            height: _labelHeight,
            fontWeight: FontWeight.w600,
            color: colors.textSecondary,
          ),
        ),
        const SizedBox(height: AppSpacing.fieldLabelGap),
        SizedBox(
          height: AppSpacing.controlHeight,
          child: TextField(
            key: EmailPasswordSignInForm.emailFieldKey,
            controller: _emailController,
            focusNode: _emailFocusNode,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            autofillHints: const [AutofillHints.email],
            style: const TextStyle(
              fontFamily: AppFonts.nunito,
              fontSize: 14,
              height: 20 / 14,
              fontWeight: FontWeight.w500,
            ),
            onChanged: (_) {
              if (_emailError != null) {
                setState(() => _emailError = null);
              }
            },
            decoration: InputDecoration(
              hintText: S.emailPlaceholderSignIn,
              filled: true,
              fillColor: colors.bgSurface,
              hoverColor: Colors.transparent,
              // D1: isDense:true made _BorderContainer = text height (~20)
              // while SizedBox/InputDecorator stayed 48. Non-dense + padY
              // uses kMinInteractiveDimension so the painted outline is 48.
              isDense: false,
              constraints: const BoxConstraints.tightFor(
                height: AppSpacing.controlHeight,
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.sm + AppSpacing.xs,
              ),
              errorText: null,
              border: _fieldBorder(colors, hasError),
              enabledBorder: _fieldBorder(colors, hasError),
              focusedBorder: _fieldBorder(colors, hasError, focused: true),
              errorBorder: _fieldBorder(colors, true),
              focusedErrorBorder: _fieldBorder(colors, true, focused: true),
            ),
          ),
        ),
        SizedBox(
          height: AppSpacing.fieldErrorSlot,
          child: Align(
            alignment: Alignment.centerLeft,
            child:
                _emailError != null
                    ? Text(
                      _emailError!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: AppFonts.nunito,
                        fontSize: _errorSize,
                        height: _errorHeight,
                        fontWeight: FontWeight.w500,
                        color: colors.error,
                      ),
                    )
                    : null,
          ),
        ),
      ],
    );
  }

  Widget _buildPasswordField(AppColorScheme colors) {
    final hasError = _passwordError != null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          S.passwordLabel,
          style: TextStyle(
            fontFamily: AppFonts.nunito,
            fontSize: _labelSize,
            height: _labelHeight,
            fontWeight: FontWeight.w600,
            color: colors.textSecondary,
          ),
        ),
        const SizedBox(height: AppSpacing.fieldLabelGap),
        SizedBox(
          height: AppSpacing.controlHeight,
          child: TextField(
            key: EmailPasswordSignInForm.passwordFieldKey,
            controller: _passwordController,
            focusNode: _passwordFocusNode,
            obscureText: _obscurePassword,
            textInputAction: TextInputAction.done,
            autofillHints: const [AutofillHints.password],
            style: const TextStyle(
              fontFamily: AppFonts.nunito,
              fontSize: 14,
              height: 20 / 14,
              fontWeight: FontWeight.w500,
            ),
            onChanged: (_) {
              if (_passwordError != null) {
                setState(() => _passwordError = null);
              }
            },
            onSubmitted: (_) => _handleSignIn(),
            decoration: InputDecoration(
              hintText: S.passwordPlaceholder,
              filled: true,
              fillColor: colors.bgSurface,
              hoverColor: Colors.transparent,
              isDense: false,
              constraints: const BoxConstraints.tightFor(
                height: AppSpacing.controlHeight,
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.sm + AppSpacing.xs,
              ),
              errorText: null,
              border: _fieldBorder(colors, hasError),
              enabledBorder: _fieldBorder(colors, hasError),
              focusedBorder: _fieldBorder(colors, hasError, focused: true),
              errorBorder: _fieldBorder(colors, true),
              focusedErrorBorder: _fieldBorder(colors, true, focused: true),
              suffixIcon: SizedBox(
                width: AppSpacing.controlHeight,
                height: AppSpacing.controlHeight,
                child: IconButton(
                  key: EmailPasswordSignInForm.eyeButtonKey,
                  padding: EdgeInsets.zero,
                  icon: Icon(
                    _obscurePassword
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                    size: 20,
                    color: colors.textSecondary,
                  ),
                  onPressed: () {
                    setState(() => _obscurePassword = !_obscurePassword);
                  },
                  tooltip: _obscurePassword ? S.showPassword : S.hidePassword,
                ),
              ),
            ),
          ),
        ),
        SizedBox(
          height: AppSpacing.fieldErrorSlot,
          child: Align(
            alignment: Alignment.centerLeft,
            child:
                _passwordError != null
                    ? Text(
                      _passwordError!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontFamily: AppFonts.nunito,
                        fontSize: _errorSize,
                        height: _errorHeight,
                        fontWeight: FontWeight.w500,
                        color: colors.error,
                      ),
                    )
                    : null,
          ),
        ),
      ],
    );
  }

  OutlineInputBorder _fieldBorder(
    AppColorScheme colors,
    bool error, {
    bool focused = false,
  }) {
    final Color side;
    final double width;
    if (error) {
      side = colors.error;
      width = 1.5;
    } else if (focused) {
      side = colors.accent;
      width = 1.5;
    } else {
      side = colors.borderStrong;
      width = 1;
    }
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(AppSpacing.inputRadius),
      borderSide: BorderSide(color: side, width: width),
    );
  }

  Widget _buildForgotPasswordButton(AppColorScheme colors) {
    return TextButton(
      onPressed: widget.onForgotPassword,
      style: TextButton.styleFrom(
        padding: EdgeInsets.zero,
        minimumSize: const Size(0, AppSpacing.minTap),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
      child: Text(
        S.forgotPassword,
        style: TextStyle(
          fontFamily: AppFonts.nunito,
          fontSize: _linkSize,
          height: _linkHeight,
          fontWeight: FontWeight.w700,
          color: colors.accent,
        ),
      ),
    );
  }

  Widget _buildDivider(AppColorScheme colors) {
    return Row(
      children: [
        Expanded(child: Divider(color: colors.border, thickness: 1)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: _orPadH),
          child: Text(
            S.orDivider,
            style: TextStyle(
              fontFamily: AppFonts.nunito,
              fontSize: _orSize,
              height: _orHeight,
              fontWeight: FontWeight.w600,
              color: colors.textMuted,
            ),
          ),
        ),
        Expanded(child: Divider(color: colors.border, thickness: 1)),
      ],
    );
  }

  Widget _buildGoogleButton(AppColorScheme colors) {
    return OutlinedButton(
      key: EmailPasswordSignInForm.googleButtonKey,
      onPressed: () async {
        await widget.authService.signInWithGoogle();
      },
      style: authOutlinedButtonStyle(context),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SvgPicture.asset(
            "assets/brand/google_logo_18.svg",
            width: _googleIconSize,
            height: _googleIconSize,
          ),
          const SizedBox(width: AppSpacing.sm),
          Text(
            S.signInGoogle,
            style: TextStyle(
              fontFamily: AppFonts.nunito,
              fontSize: 16,
              height: 24 / 16,
              fontWeight: FontWeight.w700,
              color: colors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCreateAccountFooter(AppColorScheme colors) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          S.noAccount,
          style: TextStyle(
            fontFamily: AppFonts.nunito,
            fontSize: _linkSize,
            height: _linkHeight,
            fontWeight: FontWeight.w500,
            color: colors.textSecondary,
          ),
        ),
        const SizedBox(width: AppSpacing.fieldLabelGap),
        TextButton(
          onPressed: widget.onCreateAccount,
          style: TextButton.styleFrom(
            padding: EdgeInsets.zero,
            minimumSize: const Size(0, AppSpacing.controlHeight),
            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          child: Text(
            S.createAccount,
            style: TextStyle(
              fontFamily: AppFonts.nunito,
              fontSize: _linkSize,
              height: _linkHeight,
              fontWeight: FontWeight.w700,
              color: colors.accent,
            ),
          ),
        ),
      ],
    );
  }
}
