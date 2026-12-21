import "package:flutter/material.dart";
import "package:home_manager/core/l10n/strings.dart";
import "package:home_manager/core/models/home.dart";
import "package:home_manager/core/services/app_services.dart";
import "package:home_manager/core/state/session_controller.dart";
import "package:home_manager/core/theme/app_color_scheme.dart";
import "package:home_manager/core/theme/mobile_viewport.dart";
import "package:home_manager/features/homes/create_home_dialog.dart";
import "package:home_manager/features/pwa/install_home_screen_banner.dart";
import "package:home_manager/features/settings/settings_tab_page.dart";
import "package:home_manager/features/shared/app_ambient_background.dart";
import "package:home_manager/features/shared/app_loading.dart";
import "package:home_manager/features/shared/app_toast.dart";
import "package:home_manager/features/shell/app_bottom_nav.dart";
import "package:home_manager/features/shell/empty_home_view.dart";
import "package:home_manager/features/shell/mvp_chrome.dart";
import "package:home_manager/features/shell/mvp_tab_pages.dart";

class AppShell extends StatefulWidget {
  const AppShell({super.key, required this.session, required this.services});

  final SessionController session;
  final AppServices services;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _tab = 0;
  String? _boundHomeId;

  /// Set after a successful invite join; toast runs post-frame once nav exists.
  bool _pendingJoinedToast = false;

  @override
  void initState() {
    super.initState();
    _boundHomeId = widget.session.selected?.id;
  }

  @override
  void didUpdateWidget(covariant AppShell oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncHomeBinding();
  }

  void _syncHomeBinding() {
    final homeId = widget.session.selected?.id;
    if (homeId == _boundHomeId) return;
    // Keep the current tab; tab bodies use ValueKey(...-${home.id}) to reload.
    _boundHomeId = homeId;
  }

  void _scheduleJoinedToastIfNeeded(bool hasHome) {
    if (!_pendingJoinedToast || !hasHome) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_pendingJoinedToast) return;
      _pendingJoinedToast = false;
      showAppToast(context, S.joinedHome);
    });
  }

  Future<void> _joinViaCode(String code) async {
    await widget.session.invites.acceptInviteCode(code);
    await widget.session.refreshHomes();
    if (!mounted) return;
    setState(() => _pendingJoinedToast = true);
  }

  Future<void> _joinViaToken(String token) async {
    await widget.session.invites.acceptJoinToken(token);
    await widget.session.refreshHomes();
    if (!mounted) return;
    setState(() => _pendingJoinedToast = true);
  }

  void _selectHome(Home home) {
    widget.session.selectHome(home);
    setState(_syncHomeBinding);
  }

  Widget _buildSelectedTab() {
    final session = widget.session;
    final home = session.selected;
    if (home == null) return const SizedBox.shrink();

    final avatar = mvpAvatarLabel(
      session.user?.userMetadata?["full_name"] as String?,
      session.user?.email,
    );
    final userId = session.user?.id ?? "";
    switch (_tab) {
      case 1:
        return ExpensesTabPage(
          key: ValueKey("expenses-${home.id}"),
          home: home,
          services: widget.services,
          currentUserId: userId,
          avatarLabel: avatar,
          onOpenSettings: () => setState(() => _tab = 2),
        );
      case 2:
        return SettingsTabPage(
          key: ValueKey("settings-${home.id}"),
          home: home,
          homes: session.homes,
          homesApi: session.homesApi,
          invites: session.invites,
          user: session.user,
          onSelectHome: _selectHome,
          onHomesChanged: () async {
            await session.refreshHomes();
            if (mounted) setState(_syncHomeBinding);
          },
          onSelectShellTab: (index) => setState(() => _tab = index),
          onSignOut: session.signOut,
        );
      case 0:
      default:
        return OverviewTabPage(
          key: ValueKey("overview-${home.id}"),
          home: home,
          services: widget.services,
          avatarLabel: avatar,
          currentUserId: userId,
          onOpenSettings: () => setState(() => _tab = 2),
          onSelectShellTab: (index) => setState(() => _tab = index),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final session = widget.session;
    final home = session.selected;
    final colors = context.appColors;
    _scheduleJoinedToastIfNeeded(home != null);

    // Touch services so the locator stays wired for upcoming feature tabs.
    assert(widget.services.homes == widget.services.homes);

    return Stack(
      fit: StackFit.expand,
      children: [
        const AppAmbientBackground(),
        Scaffold(
          backgroundColor: Colors.transparent,
          appBar:
              home == null || _tab == 2
                  ? AppBar(
                    backgroundColor: colors.bgBase,
                    surfaceTintColor: Colors.transparent,
                    title: Text(
                      home == null ? S.appName : S.settings,
                      // Mockup MVP h1 28/36 w800 (02 / 09).
                      style: TextStyle(
                        fontSize: 28,
                        height: 36 / 28,
                        fontWeight: FontWeight.w800,
                        color: colors.textPrimary,
                      ),
                    ),
                  )
                  : null,
          body: MobileViewport(
            child: Column(
              children: [
                if (home != null && _tab == 2) const InstallHomeScreenBanner(),
                Expanded(
                  child: LoadingOverlay(
                    loading: session.loading,
                    child:
                        home == null
                            ? EmptyHomeView(
                              email: session.user?.email ?? "",
                              onAddHome:
                                  () => showCreateHomeDialog(
                                    context: context,
                                    homesApi: session.homesApi,
                                    onCreated: session.refreshHomes,
                                  ),
                              onSignOut: session.signOut,
                              onAcceptCode: _joinViaCode,
                              onAcceptToken: _joinViaToken,
                            )
                            : SafeArea(
                              top: _tab != 2,
                              bottom: false,
                              child: _buildSelectedTab(),
                            ),
                  ),
                ),
              ],
            ),
          ),
          bottomNavigationBar:
              home == null
                  ? null
                  : AppBottomNav(
                    tabIndex: _tab,
                    onTabSelected: (index) => setState(() => _tab = index),
                  ),
        ),
      ],
    );
  }
}
