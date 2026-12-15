import "package:flutter/material.dart";
import "package:flutter/services.dart";
import "package:home_manager/core/domain/invite_code.dart";
import "package:home_manager/core/domain/join_link.dart";
import "package:home_manager/core/l10n/strings.dart";
import "package:home_manager/core/models/home.dart";
import "package:home_manager/core/services/home_service.dart";
import "package:home_manager/core/services/invite_service.dart";
import "package:home_manager/core/services/pwa_install_runtime.dart";
import "package:home_manager/core/theme/app_color_scheme.dart";
import "package:home_manager/core/theme/app_spacing.dart";
import "package:home_manager/core/theme/app_theme.dart";
import "package:home_manager/core/theme/mobile_viewport.dart";
import "package:home_manager/features/shared/app_card.dart";
import "package:home_manager/features/shared/app_loading.dart";
import "package:home_manager/features/shared/app_toast.dart";
import "package:home_manager/features/shell/app_bottom_nav.dart";
import "package:qr_flutter/qr_flutter.dart";

/// Mockup 10 — Nhà & thành viên: danh sách, mã mời + QR, sao chép.
class SettingsMembersPage extends StatefulWidget {
  const SettingsMembersPage({
    super.key,
    required this.home,
    required this.homesApi,
    required this.invites,
    this.currentUserId,
    this.joinShareUrl,
    this.showShellBottomNav = false,
  });

  final Home home;
  final HomeService homesApi;
  final InviteService invites;
  final String? currentUserId;
  final String? joinShareUrl;

  /// When true, show shell bottom nav (Cài đặt selected); other tabs pop [int].
  final bool showShellBottomNav;

  static const pageTitle = S.homesAndMembers;
  static const inviteSectionTitle = S.inviteFamily;
  static const inviteHint =
      "Người thân nhập mã này hoặc quét QR ở màn “Tham gia bằng mã mời” để vào nhà.";

  @override
  State<SettingsMembersPage> createState() => _SettingsMembersPageState();
}

class _SettingsMembersPageState extends State<SettingsMembersPage> {
  List<HomeMember> _members = [];
  HomeJoinLink? _joinLink;
  String? _error;
  bool _joinLoading = false;
  bool _joinBusy = false;
  bool _removing = false;

  @override
  void initState() {
    super.initState();
    _joinLoading = widget.home.isOwner;
    _load();
  }

  String get _shareBase => widget.joinShareUrl ?? currentPwaShareUrl();

  Future<void> _load() async {
    final membersTask = widget.homesApi.listMembers(widget.home.id);
    final joinTask =
        widget.home.isOwner
            ? widget.invites.createOrGetJoinLink(widget.home.id)
            : Future<HomeJoinLink?>.value(null);

    try {
      final members = await membersTask;
      if (mounted) {
        setState(() {
          _members = members;
          _error = null;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _error = "$e");
    }

    try {
      final joinLink = await joinTask;
      if (mounted) {
        setState(() {
          _joinLink = joinLink;
          _joinLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _joinLoading = false;
          _error = "$e";
        });
      }
    }
  }

  String _removeError(String raw) {
    final lower = raw.toLowerCase();
    if (lower.contains("cannot remove yourself")) {
      return S.removeMemberSelf;
    }
    if (lower.contains("cannot remove") && lower.contains("owner")) {
      return S.removeMemberOwner;
    }
    if (lower.contains("only owner")) {
      return S.roleOwnerOnly;
    }
    return raw;
  }

  Future<void> _rotateJoinLink() async {
    setState(() {
      _joinBusy = true;
      _error = null;
    });
    try {
      final link = await widget.invites.createOrGetJoinLink(
        widget.home.id,
        rotate: true,
      );
      if (mounted) {
        setState(() => _joinLink = link);
        showAppToast(context, S.joinQrRotated);
      }
    } catch (e) {
      if (mounted) setState(() => _error = "$e");
    } finally {
      if (mounted) setState(() => _joinBusy = false);
    }
  }

  Future<void> _copyInviteCode(String code) async {
    await Clipboard.setData(ClipboardData(text: code));
    if (!mounted) return;
    showAppToast(context, S.inviteCodeCopied);
  }

  Future<void> _removeMember(HomeMember member) async {
    final label = member.displayName ?? member.email ?? member.userId;
    final confirmed = await showDialog<bool>(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text(S.removeMemberTitle),
            content: Text(S.removeMemberConfirmHint(label)),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text(S.cancel),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(context, true),
                style: FilledButton.styleFrom(
                  backgroundColor: Theme.of(context).colorScheme.error,
                ),
                child: const Text(S.removeMember),
              ),
            ],
          ),
    );
    if (confirmed != true || !mounted) return;
    setState(() {
      _removing = true;
      _error = null;
    });
    try {
      await widget.homesApi.removeMember(
        homeId: widget.home.id,
        userId: member.userId,
      );
      final members = await widget.homesApi.listMembers(widget.home.id);
      if (mounted) {
        setState(() => _members = members);
        showAppToast(
          context,
          S.toastMemberRemoved,
          kind: AppToastKind.destructive,
        );
      }
    } catch (e) {
      if (mounted) setState(() => _error = _removeError("$e"));
    } finally {
      if (mounted) setState(() => _removing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final owner = widget.home.isOwner;
    final joinUrl =
        _joinLink == null
            ? null
            : JoinLink.httpsJoinUrl(
              baseUrl: _shareBase,
              token: _joinLink!.token,
            );
    final displayCode =
        _joinLink?.code == null || _joinLink!.code!.isEmpty
            ? null
            : InviteCode.formatDisplay(_joinLink!.code!);

    return LoadingOverlay(
      loading: _joinBusy || _removing,
      child: Scaffold(
        backgroundColor: colors.bgBase,
        appBar: AppBar(
          backgroundColor: colors.bgBase,
          surfaceTintColor: Colors.transparent,
          centerTitle: false,
          titleSpacing: 0,
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                SettingsMembersPage.pageTitle,
                style: TextStyle(
                  fontSize: 22,
                  height: 28 / 22,
                  fontWeight: FontWeight.w700,
                  color: colors.textPrimary,
                  fontFamily: AppFonts.nunito,
                ),
              ),
              Text(
                widget.home.name,
                style: TextStyle(
                  fontSize: 12,
                  height: 16 / 12,
                  fontWeight: FontWeight.w500,
                  color: colors.textMuted,
                  fontFamily: AppFonts.nunito,
                ),
              ),
            ],
          ),
        ),
        body: MobileViewport(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(
              0,
              8,
              0,
              AppSpacing.lg,
            ),
            children: [
              Text(
                S.membersSectionCount(_members.length),
                style: TextStyle(
                  fontSize: 18,
                  height: 24 / 18,
                  fontWeight: FontWeight.w700,
                  color: colors.textPrimary,
                  fontFamily: AppFonts.nunito,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              AppCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    for (var i = 0; i < _members.length; i++)
                      _MemberTile(
                        member: _members[i],
                        isYou: _members[i].userId == widget.currentUserId,
                        canRemove:
                            owner &&
                            _members[i].userId != widget.currentUserId &&
                            _members[i].role != "owner",
                        showDivider: i < _members.length - 1,
                        onRemove: () => _removeMember(_members[i]),
                      ),
                  ],
                ),
              ),
              if (owner) ...[
                const SizedBox(height: AppSpacing.lg),
                Text(
                  SettingsMembersPage.inviteSectionTitle,
                  style: TextStyle(
                    fontSize: 18,
                    height: 24 / 18,
                    fontWeight: FontWeight.w700,
                    color: colors.textPrimary,
                    fontFamily: AppFonts.nunito,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                if (_joinLoading)
                  const AppCard(
                    child: SizedBox(
                      height: 160,
                      child: Center(child: AppLoader.compact()),
                    ),
                  )
                else if (joinUrl != null)
                  AppCard(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.md,
                      AppSpacing.md,
                      AppSpacing.md,
                      0,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            DecoratedBox(
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(
                                  AppSpacing.inputRadius,
                                ),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(8),
                                child: QrImageView(
                                  data: joinUrl,
                                  size: 132,
                                  backgroundColor: Colors.white,
                                ),
                              ),
                            ),
                            const SizedBox(width: AppSpacing.md),
                            Expanded(
                              child: SizedBox(
                                height: 148,
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      S.inviteCodeLabel,
                                      style: TextStyle(
                                        fontSize: 12,
                                        height: 16 / 12,
                                        fontWeight: FontWeight.w600,
                                        color: colors.textMuted,
                                        fontFamily: AppFonts.nunito,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      displayCode ?? "—",
                                      style: TextStyle(
                                        fontSize: 28,
                                        height: 36 / 28,
                                        fontWeight: FontWeight.w800,
                                        letterSpacing: 2,
                                        color: colors.accent,
                                        fontFamily: AppFonts.nunito,
                                      ),
                                    ),
                                    const SizedBox(height: AppSpacing.sm),
                                    SizedBox(
                                      height: 44,
                                      child: OutlinedButton.icon(
                                        onPressed:
                                            _joinBusy || displayCode == null
                                                ? null
                                                : () => _copyInviteCode(
                                                  _joinLink!.code!,
                                                ),
                                        icon: Icon(
                                          Icons.content_copy,
                                          size: 18,
                                          color: colors.accent,
                                        ),
                                        label: Text(
                                          S.inviteCodeCopy,
                                          style: TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w700,
                                            color: colors.accent,
                                            fontFamily: AppFonts.nunito,
                                          ),
                                        ),
                                        style: OutlinedButton.styleFrom(
                                          side: BorderSide(
                                            color: colors.borderStrong,
                                          ),
                                          shape: RoundedRectangleBorder(
                                            borderRadius:
                                                BorderRadius.circular(
                                              AppSpacing.inputRadius,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          SettingsMembersPage.inviteHint,
                          style: TextStyle(
                            fontSize: 12,
                            height: 16 / 12,
                            fontWeight: FontWeight.w500,
                            color: colors.textMuted,
                            fontFamily: AppFonts.nunito,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Align(
                          alignment: Alignment.centerLeft,
                          child: TextButton.icon(
                            onPressed: _joinBusy ? null : _rotateJoinLink,
                            icon: Icon(
                              Icons.refresh_rounded,
                              size: 20,
                              color: colors.accent,
                            ),
                            label: Text(
                              S.joinQrRegenerate,
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: colors.accent,
                                fontFamily: AppFonts.nunito,
                              ),
                            ),
                            style: TextButton.styleFrom(
                              padding: const EdgeInsets.only(bottom: 18),
                              minimumSize: const Size(0, 44),
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              alignment: Alignment.topLeft,
                            ),
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  SizedBox(
                    height: 48,
                    child: OutlinedButton(
                      onPressed: _joinBusy ? null : _rotateJoinLink,
                      child: const Text(S.joinQrCreate),
                    ),
                  ),
              ],
              if (_error != null)
                Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.sm),
                  child: Text(_error!, style: TextStyle(color: colors.error)),
                ),
            ],
          ),
        ),
        bottomNavigationBar:
            widget.showShellBottomNav
                ? AppBottomNav(
                  tabIndex: 2,
                  onTabSelected: (index) {
                    if (index == 2) return;
                    Navigator.of(context).pop(index);
                  },
                )
                : null,
      ),
    );
  }
}

class _MemberTile extends StatelessWidget {
  const _MemberTile({
    required this.member,
    required this.isYou,
    required this.canRemove,
    required this.showDivider,
    required this.onRemove,
  });

  final HomeMember member;
  final bool isYou;
  final bool canRemove;
  final bool showDivider;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final label = member.displayName ?? member.email ?? member.userId;
    final isOwner = member.role == "owner";
    final title = isYou ? "$label (bạn)" : label;
    final subtitle =
        isOwner
            ? (member.email ?? S.owner)
            : S.member;

    return Column(
      children: [
        SizedBox(
          height: 64,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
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
                    label.isNotEmpty ? label[0].toUpperCase() : "?",
                    style: TextStyle(
                      color: colors.accent,
                      fontWeight: FontWeight.w700,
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
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              title,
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
                          ),
                          if (isOwner) ...[
                            const SizedBox(width: 12),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: colors.accentTint,
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                S.owner,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: colors.accent,
                                  fontFamily: AppFonts.nunito,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                      Text(
                        subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12,
                          height: 16 / 12,
                          fontWeight: FontWeight.w500,
                          color: colors.textMuted,
                          fontFamily: AppFonts.nunito,
                        ),
                      ),
                    ],
                  ),
                ),
                if (!isOwner && canRemove)
                  SizedBox(
                    width: 44,
                    height: 44,
                    child: IconButton(
                      onPressed: onRemove,
                      icon: Icon(
                        Icons.more_horiz_rounded,
                        color: colors.textMuted,
                      ),
                      tooltip: S.removeMember,
                    ),
                  ),
              ],
            ),
          ),
        ),
        if (showDivider)
          Divider(
            height: 1,
            thickness: 1,
            indent: 68,
            color: colors.divider,
          ),
      ],
    );
  }
}
