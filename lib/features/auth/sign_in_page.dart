import "package:flutter/material.dart";
import "package:home_manager/core/l10n/strings.dart";
import "package:home_manager/core/services/auth_service.dart";
import "package:home_manager/core/services/join_link_store.dart";
import "package:home_manager/core/theme/app_color_scheme.dart";
import "package:home_manager/core/theme/app_spacing.dart";
import "package:home_manager/core/theme/app_theme.dart";
import "package:home_manager/core/theme/mobile_viewport.dart";
import "package:home_manager/features/auth/create_account_page.dart";
import "package:home_manager/features/auth/email_password_sign_in_form.dart";
import "package:home_manager/features/auth/forgot_password_page.dart";
import "package:home_manager/features/auth/join_invite_banner.dart";
import "package:home_manager/features/shared/app_brand_logo.dart";

class SignInPage extends StatefulWidget {
  const SignInPage({super.key, required this.authService, this.error});

  final AuthService authService;
  final String? error;

  @override
  State<SignInPage> createState() => _SignInPageState();
}

class _SignInPageState extends State<SignInPage> {
  /// `null` while the pending join token is still loading.
  bool? _hasJoinInvite;

  static const double _logoSize = 72;
  static const double _titleSize = 28;
  static const double _titleHeight = 36 / 28;
  static const double _bodySize = 14;
  static const double _bodyHeight = 20 / 14;
  static const double _bannerToLogoGap = 16;
  static const double _logoToTitleGap = 16;
  static const double _titleToTaglineGap = 4;
  static const double _taglineToHintGap = 8;
  static const double _hintToFormGap = 24;
  static const double _sessionErrorGap = 8;

  @override
  void initState() {
    super.initState();
    _loadJoinInvite();
  }

  Future<void> _loadJoinInvite() async {
    final token = await JoinLinkStore.read();
    if (!mounted) return;
    setState(() => _hasJoinInvite = token != null);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final showBanner = _hasJoinInvite == true;

    return Scaffold(
      backgroundColor: colors.bgBase,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
            child: MobileViewport(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (showBanner) ...[
                    const JoinInviteBanner(),
                    const SizedBox(height: _bannerToLogoGap),
                  ],
                  const Center(child: AppBrandLogo(size: _logoSize)),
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
                      fontSize: _bodySize,
                      height: _bodyHeight,
                      fontWeight: FontWeight.w600,
                      color: colors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: _taglineToHintGap),
                  Text(
                    S.signInHint,
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: AppFonts.nunito,
                      fontSize: _bodySize,
                      height: _bodyHeight,
                      fontWeight: FontWeight.w500,
                      color: colors.textMuted,
                    ),
                  ),
                  if (widget.error != null) ...[
                    const SizedBox(height: _sessionErrorGap),
                    Text(
                      widget.error!,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: AppFonts.nunito,
                        fontSize: _bodySize,
                        height: _bodyHeight,
                        fontWeight: FontWeight.w600,
                        color: colors.error,
                      ),
                    ),
                  ],
                  const SizedBox(height: _hintToFormGap),
                  EmailPasswordSignInForm(
                    authService: widget.authService,
                    onForgotPassword: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder:
                              (_) => ForgotPasswordPage(
                                authService: widget.authService,
                              ),
                        ),
                      );
                    },
                    onCreateAccount: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder:
                              (_) => CreateAccountPage(
                                authService: widget.authService,
                              ),
                        ),
                      );
                    },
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

class MissingConfigPage extends StatelessWidget {
  const MissingConfigPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Padding(
        padding: EdgeInsets.all(AppSpacing.lg),
        child: Center(child: Text(S.missingConfig)),
      ),
    );
  }
}
