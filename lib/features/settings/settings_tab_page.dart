import "package:flutter/material.dart";
import "package:home_manager/core/l10n/strings.dart";
import "package:home_manager/core/models/home.dart";
import "package:home_manager/core/navigation/app_page_route.dart";
import "package:home_manager/core/services/home_service.dart";
import "package:home_manager/core/services/invite_service.dart";
import "package:home_manager/core/theme/app_color_scheme.dart";
import "package:home_manager/core/theme/app_spacing.dart";
import "package:home_manager/core/theme/app_theme.dart";
import "package:home_manager/features/homes/create_home_dialog.dart";
import "package:home_manager/features/settings/mvp_schedule_page.dart";
import "package:home_manager/features/settings/settings_members_page.dart";
import "package:home_manager/features/shared/app_card.dart";
import "package:home_manager/features/shared/list_group.dart";
import "package:home_manager/features/shell/home_picker_sheet.dart";
import "package:supabase_flutter/supabase_flutter.dart";

/// MVP Cài đặt (mockup 09): nhà hiện tại, thành viên, tài khoản, đăng xuất.
class SettingsTabPage extends StatefulWidget {
  const SettingsTabPage({
    super.key,
    required this.home,
    required this.homes,
    required this.homesApi,
    required this.invites,
    required this.user,
    required this.onSelectHome,
    required this.onHomesChanged,
    required this.onSignOut,
    this.onSelectShellTab,
  });

  final Home home;
  final List<Home> homes;
  final HomeService homesApi;
  final InviteService invites;
  final User? user;
  final ValueChanged<Home> onSelectHome;
  final VoidCallback onHomesChanged;
  final VoidCallback onSignOut;

  /// When members page bottom-nav picks another shell tab, pop and select it.
  final ValueChanged<int>? onSelectShellTab;

  @override
  State<SettingsTabPage> createState() => _SettingsTabPageState();
}

class _SettingsTabPageState extends State<SettingsTabPage> {
  List<HomeMember> _members = [];
  bool _loadingMembers = true;

  @override
  void initState() {
    super.initState();
    _loadMembers();
  }

  @override
  void didUpdateWidget(covariant SettingsTabPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.home.id != widget.home.id) {
      _loadMembers();
    }
  }

  Future<void> _loadMembers() async {
    setState(() => _loadingMembers = true);
    try {
      final members = await widget.homesApi.listMembers(widget.home.id);
      if (!mounted) return;
      setState(() {
        _members = members;
        _loadingMembers = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _loadingMembers = false);
    }
  }

  String get _displayName {
    final user = widget.user;
    final name = user?.userMetadata?["full_name"] as String?;
    if (name != null && name.trim().isNotEmpty) return name.trim();
    return user?.email ?? S.settingsAccount;
  }

  String get _email => widget.user?.email ?? "";

  String get _roleLine {
    if (_loadingMembers) {
      return "… thành viên · ${widget.home.isOwner ? S.youAreOwner : S.youAreMember}";
    }
    return S.memberCountRoleLine(_members.length, isOwner: widget.home.isOwner);
  }

  String get _memberNames {
    if (_loadingMembers) return "…";
    if (_members.isEmpty) return S.noMembersYet;
    return _members
        .map((m) => m.displayName ?? m.email ?? "?")
        .take(3)
        .join(", ");
  }

  String get _scheduleSubtitle {
    final photo = widget.home.photoDueDay;
    final pay = widget.home.paydayDay;
    final parts = <String>[];
    if (photo != null) parts.add(S.scheduleMeterDay(photo));
    if (pay != null) parts.add(S.scheduleSalaryDay(pay));
    if (parts.isEmpty) return S.scheduleNotSet;
    return parts.join(" · ");
  }

  Future<void> _switchHome() async {
    await showHomePickerSheet(
      context: context,
      homes: widget.homes,
      selected: widget.home,
      onSelected: widget.onSelectHome,
      onAddHome: _createHome,
    );
  }

  Future<void> _createHome() async {
    await showCreateHomeDialog(
      context: context,
      homesApi: widget.homesApi,
      onCreated: widget.onHomesChanged,
    );
  }

  Future<void> _openSchedule() async {
    final tab = await Navigator.of(context).push<int>(
      AppPageRoute<int>(
        page: MvpSchedulePage(
          key: ValueKey("schedule-${widget.home.id}"),
          home: widget.home,
          homesApi: widget.homesApi,
          onChanged: widget.onHomesChanged,
        ),
      ),
    );
    if (tab != null) widget.onSelectShellTab?.call(tab);
  }

  Future<void> _openMembers() async {
    final tab = await Navigator.of(context).push<int>(
      AppPageRoute<int>(
        page: SettingsMembersPage(
          key: ValueKey("members-${widget.home.id}"),
          home: widget.home,
          homesApi: widget.homesApi,
          invites: widget.invites,
          currentUserId: widget.user?.id,
          showShellBottomNav: true,
        ),
      ),
    );
    if (tab != null) widget.onSelectShellTab?.call(tab);
  }

  Widget _tintIcon(IconData icon) {
    final colors = context.appColors;
    return Container(
      width: 40,
      height: 40,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: colors.accentTint,
      ),
      child: Icon(icon, color: colors.accent, size: 22),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final initial =
        _displayName.isNotEmpty ? _displayName[0].toUpperCase() : "?";

    return ListView(
      // Mockup 09: label "Nhà hiện tại" ~60–80, home card 88–224.
      padding: const EdgeInsets.fromLTRB(0, 4, 0, AppSpacing.lg),
      children: [
        Text(
          S.currentHome,
          style: TextStyle(
            fontSize: 12,
            height: 20 / 12,
            fontWeight: FontWeight.w600,
            color: colors.textMuted,
            fontFamily: AppFonts.nunito,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: colors.accentTint,
                    ),
                    child: Icon(
                      Icons.home_outlined,
                      color: colors.accent,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.home.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 16,
                            height: 24 / 16,
                            fontWeight: FontWeight.w700,
                            color: colors.textPrimary,
                            fontFamily: AppFonts.nunito,
                          ),
                        ),
                        Text(
                          _roleLine,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12,
                            height: 16 / 12,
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
              const SizedBox(height: AppSpacing.md),
              Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 48,
                      child: OutlinedButton.icon(
                        onPressed: _switchHome,
                        icon: Icon(
                          Icons.swap_horiz_rounded,
                          size: 20,
                          color: colors.accent,
                        ),
                        label: Text(
                          S.changeHome,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: colors.accent,
                            fontFamily: AppFonts.nunito,
                          ),
                        ),
                        style: OutlinedButton.styleFrom(
                          side: BorderSide(color: colors.borderStrong),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(
                              AppSpacing.inputRadius,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: SizedBox(
                      height: 48,
                      child: OutlinedButton.icon(
                        onPressed: _createHome,
                        icon: Icon(Icons.add, size: 20, color: colors.accent),
                        label: Text(
                          S.createNewHome,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: colors.accent,
                            fontFamily: AppFonts.nunito,
                          ),
                        ),
                        style: OutlinedButton.styleFrom(
                          side: BorderSide(color: colors.borderStrong),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(
                              AppSpacing.inputRadius,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        ListGroup(
          children: [
            ListGroupRow(
              height: ListGroupRowHeight.h64,
              leading: _tintIcon(Icons.people_outline_rounded),
              title: S.members,
              subtitle: _memberNames,
              trailing: Icon(
                Icons.chevron_right_rounded,
                color: colors.textMuted,
              ),
              onTap: _openMembers,
            ),
            ListGroupRow(
              height: ListGroupRowHeight.h64,
              showDivider: false,
              leading: _tintIcon(Icons.calendar_month_outlined),
              title: S.settingsSchedule,
              subtitle: _scheduleSubtitle,
              trailing: Icon(
                Icons.chevron_right_rounded,
                color: colors.textMuted,
              ),
              onTap: _openSchedule,
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),
        Text(
          S.settingsAccount,
          style: TextStyle(
            fontSize: 12,
            height: 20 / 12,
            fontWeight: FontWeight.w600,
            color: colors.textMuted,
            fontFamily: AppFonts.nunito,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        AppCard(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          child: SizedBox(
            height: 64,
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: colors.accentTint,
                  ),
                  child: Text(
                    initial,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: colors.accent,
                      fontFamily: AppFonts.nunito,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        _displayName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 16,
                          height: 24 / 16,
                          fontWeight: FontWeight.w700,
                          color: colors.textPrimary,
                          fontFamily: AppFonts.nunito,
                        ),
                      ),
                      Text(
                        _email,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12,
                          height: 16 / 12,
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
        ),
        const SizedBox(height: 20),
        SizedBox(
          height: 48,
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: widget.onSignOut,
            icon: Icon(Icons.logout_rounded, size: 20, color: colors.error),
            label: Text(
              S.signOut,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: colors.error,
                fontFamily: AppFonts.nunito,
              ),
            ),
            style: OutlinedButton.styleFrom(
              foregroundColor: colors.error,
              side: BorderSide(color: colors.error),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppSpacing.inputRadius),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
