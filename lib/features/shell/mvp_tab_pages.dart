import "package:flutter/material.dart";
import "package:home_manager/core/domain/meter_math.dart";
import "package:home_manager/core/domain/month_clamp.dart";
import "package:home_manager/core/format/vnd_format.dart";
import "package:home_manager/core/l10n/strings.dart";
import "package:home_manager/core/logging/app_log.dart";
import "package:home_manager/core/models/home.dart";
import "package:home_manager/core/navigation/app_page_route.dart";
import "package:home_manager/core/services/app_services.dart";
import "package:home_manager/core/services/overview_service.dart";
import "package:home_manager/core/theme/app_color_scheme.dart";
import "package:home_manager/core/theme/app_icons.dart";
import "package:home_manager/core/theme/app_spacing.dart";
import "package:home_manager/core/theme/app_theme.dart";
import "package:home_manager/features/expenses/mvp_expenses_tab.dart";
import "package:home_manager/features/income/mvp_income_page.dart";
import "package:home_manager/features/shared/app_card.dart";
import "package:home_manager/features/shared/error_view.dart";
import "package:home_manager/features/shared/list_group.dart";
import "package:home_manager/features/shared/loading_view.dart";
import "package:home_manager/features/shell/mvp_chrome.dart";
import "package:home_manager/features/utilities/mvp_utility_page.dart";

enum _OverviewBannerKind { photo, payday, remind }

class OverviewTabPage extends StatefulWidget {
  const OverviewTabPage({
    super.key,
    required this.home,
    required this.services,
    required this.avatarLabel,
    required this.currentUserId,
    this.onOpenSettings,
    this.onSelectShellTab,
    this.now,
    this.loadOverview,
  });

  final Home home;
  final AppServices services;
  final String avatarLabel;
  final String currentUserId;
  final VoidCallback? onOpenSettings;
  final ValueChanged<int>? onSelectShellTab;
  final DateTime? now;
  final Future<MvpOverviewData> Function(String homeId)? loadOverview;

  @override
  State<OverviewTabPage> createState() => _OverviewTabPageState();
}

class _OverviewTabPageState extends State<OverviewTabPage> {
  MvpOverviewData? _data;
  bool _loading = true;
  bool _failed = false;

  DateTime get _now => widget.now ?? DateTime.now();

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(covariant OverviewTabPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.home.id != widget.home.id) {
      _data = null;
      _load();
    }
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _failed = false;
    });
    try {
      final data =
          widget.loadOverview != null
              ? await widget.loadOverview!(widget.home.id)
              : await OverviewService(
                widget.services,
              ).loadMvp(widget.home.id, month: currentMonth(_now));
      if (!mounted) return;
      setState(() {
        _data = data;
        _loading = false;
      });
    } catch (e, st) {
      AppLog.e("overview load failed", error: e, stackTrace: st);
      if (!mounted) return;
      setState(() {
        _failed = true;
        _loading = false;
      });
    }
  }

  _OverviewBannerKind? get _banner {
    final home = widget.home;
    if (DayOfMonth.isToday(home.photoDueDay, _now)) {
      return _OverviewBannerKind.photo;
    }
    if (DayOfMonth.isToday(home.paydayDay, _now)) {
      return _OverviewBannerKind.payday;
    }
    if (DayOfMonth.isToday(home.remindDay, _now)) {
      return _OverviewBannerKind.remind;
    }
    return null;
  }

  Future<int?> _push(Widget page) {
    return Navigator.of(context).push<int>(AppPageRoute<int>(page: page));
  }

  Future<void> _openUtility(MvpUtilityKind kind) async {
    final tab = await _push(
      MvpUtilityPage(
        kind: kind,
        home: widget.home,
        services: widget.services,
        tabIndex: 0,
      ),
    );
    if (tab != null) widget.onSelectShellTab?.call(tab);
    if (mounted) await _load();
  }

  Future<void> _openIncome() async {
    final tab = await _push(
      MvpIncomePage(
        home: widget.home,
        services: widget.services,
        currentUserId: widget.currentUserId,
        tabIndex: 0,
      ),
    );
    if (tab != null) widget.onSelectShellTab?.call(tab);
    if (mounted) await _load();
  }

  @override
  Widget build(BuildContext context) {
    final month = currentMonth(_now);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        MvpTabHeader(
          title: S.overview,
          avatarLabel: widget.avatarLabel,
          subtitle: S.overviewHomeMonth(
            widget.home.name,
            month.month,
            month.year,
          ),
          onAvatarTap: widget.onOpenSettings,
        ),
        Expanded(child: _body(month)),
      ],
    );
  }

  Widget _body(DateTime month) {
    if (_loading && _data == null) return const LoadingView();
    if (_failed && _data == null) {
      return ErrorView(
        message: S.loadFailedTitle,
        description: S.loadFailedHint,
        onRetry: _load,
      );
    }
    final data = _data!;
    final banner = _banner;
    return ListView(
      padding: const EdgeInsets.only(bottom: AppSpacing.lg),
      children: [
        if (banner != null) ...[
          _ReminderCard(
            kind: banner,
            month: month.month,
            onAction: () {
              switch (banner) {
                case _OverviewBannerKind.photo:
                  _openUtility(MvpUtilityKind.electricity);
                case _OverviewBannerKind.payday:
                  _openIncome();
                case _OverviewBannerKind.remind:
                  widget.onSelectShellTab?.call(1);
              }
            },
          ),
          const SizedBox(height: 16),
        ],
        const MvpSectionLabel(S.thisMonth),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: _SummaryTile(
                icon: AppIcons.electricity,
                iconColor: context.appColors.accent,
                label: S.electricity,
                value:
                    data.currentElectricity == null
                        ? S.notEntered
                        : VndFormat.dong(data.currentElectricity!.amountVnd),
                valueMuted: data.currentElectricity == null,
                subtitle:
                    data.previousElectricity == null
                        ? null
                        : S.previousMonthAmount(
                          DateTime(month.year, month.month - 1).month,
                          VndFormat.dong(data.previousElectricity!.amountVnd),
                        ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _SummaryTile(
                icon: AppIcons.water,
                iconColor: context.appColors.info,
                label: S.water,
                value:
                    data.currentWater == null
                        ? S.notEntered
                        : VndFormat.dong(data.currentWater!.amountVnd),
                valueMuted: data.currentWater == null,
                subtitle:
                    data.previousWater == null
                        ? null
                        : S.previousMonthAmount(
                          DateTime(month.year, month.month - 1).month,
                          VndFormat.dong(data.previousWater!.amountVnd),
                        ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _SummaryTile(
                icon: Icons.north_east_rounded,
                iconColor: context.appColors.error,
                label: S.spendShort,
                value: VndFormat.dong(data.monthExpenses),
                valueColor: context.appColors.error,
                subtitle: S.itemCount(data.expenseCount),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _SummaryTile(
                icon: Icons.south_west_rounded,
                iconColor: context.appColors.success,
                label: S.incomeShort,
                value: VndFormat.dong(data.monthIncome),
                valueColor: context.appColors.success,
                subtitle: S.itemCount(data.incomeCount),
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),
        const MvpSectionLabel(S.quickOpen),
        const SizedBox(height: 8),
        ListGroup(
          children: [
            ListGroupRow(
              height: ListGroupRowHeight.h64,
              leading: _QuickIcon(
                icon: AppIcons.electricity,
                color: context.appColors.accent,
              ),
              title: S.electricity,
              subtitle: S.recordMeterMonth(month.month),
              trailing: Icon(
                Icons.chevron_right_rounded,
                color: context.appColors.textMuted,
              ),
              onTap: () => _openUtility(MvpUtilityKind.electricity),
            ),
            ListGroupRow(
              height: ListGroupRowHeight.h64,
              leading: _QuickIcon(
                icon: AppIcons.water,
                color: context.appColors.info,
              ),
              title: S.water,
              subtitle: S.recordMeterMonth(month.month),
              trailing: Icon(
                Icons.chevron_right_rounded,
                color: context.appColors.textMuted,
              ),
              onTap: () => _openUtility(MvpUtilityKind.water),
            ),
            ListGroupRow(
              height: ListGroupRowHeight.h64,
              showDivider: false,
              leading: _QuickIcon(
                icon: AppIcons.income,
                color: context.appColors.success,
              ),
              title: S.income,
              subtitle: S.incomeQuickSubtitle(
                data.incomeCount,
                VndFormat.dong(data.monthIncome),
              ),
              trailing: Icon(
                Icons.chevron_right_rounded,
                color: context.appColors.textMuted,
              ),
              onTap: _openIncome,
            ),
          ],
        ),
      ],
    );
  }
}

class ExpensesTabPage extends StatelessWidget {
  const ExpensesTabPage({
    super.key,
    required this.home,
    required this.services,
    required this.currentUserId,
    required this.avatarLabel,
    this.onOpenSettings,
    this.now,
  });

  final Home home;
  final AppServices services;
  final String currentUserId;
  final String avatarLabel;
  final VoidCallback? onOpenSettings;
  final DateTime? now;

  @override
  Widget build(BuildContext context) {
    return MvpExpensesTab(
      home: home,
      services: services,
      currentUserId: currentUserId,
      avatarLabel: avatarLabel,
      onOpenSettings: onOpenSettings,
      now: now,
    );
  }
}

class _ReminderCard extends StatelessWidget {
  const _ReminderCard({
    required this.kind,
    required this.month,
    required this.onAction,
  });

  final _OverviewBannerKind kind;
  final int month;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final title = switch (kind) {
      _OverviewBannerKind.photo => S.bannerPhotoTitle,
      _OverviewBannerKind.payday => S.bannerPaydayTitle,
      _OverviewBannerKind.remind => S.bannerRemindTitle,
    };
    final body = switch (kind) {
      _OverviewBannerKind.photo => S.bannerPhotoBody(month),
      _OverviewBannerKind.payday => S.bannerPaydayBody,
      _OverviewBannerKind.remind => S.bannerRemindBody,
    };
    final action = switch (kind) {
      _OverviewBannerKind.photo => S.bannerPhotoAction,
      _OverviewBannerKind.payday => S.bannerPaydayAction,
      _OverviewBannerKind.remind => S.expenses,
    };
    final icon = switch (kind) {
      _OverviewBannerKind.photo => Icons.photo_camera_outlined,
      _OverviewBannerKind.payday => Icons.payments_outlined,
      _OverviewBannerKind.remind => Icons.event_available_outlined,
    };
    final iconColor = switch (kind) {
      _OverviewBannerKind.photo => colors.accent,
      _OverviewBannerKind.payday => colors.success,
      _OverviewBannerKind.remind => colors.textMuted,
    };
    return AppCard(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: iconColor.withValues(alpha: 0.16),
            ),
            child: Icon(icon, color: iconColor, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 15,
                    height: 20 / 15,
                    fontWeight: FontWeight.w700,
                    color: colors.textPrimary,
                    fontFamily: AppFonts.nunito,
                  ),
                ),
                Text(
                  body,
                  maxLines: 2,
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
          const SizedBox(width: 8),
          FilledButton(
            onPressed: onAction,
            style: FilledButton.styleFrom(
              backgroundColor: colors.accentFill,
              foregroundColor: colors.onAccent,
              minimumSize: const Size(64, 44),
              padding: const EdgeInsets.symmetric(horizontal: 16),
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Text(
              action,
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                fontFamily: AppFonts.nunito,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryTile extends StatelessWidget {
  const _SummaryTile({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.value,
    this.subtitle,
    this.valueColor,
    this.valueMuted = false,
  });

  final IconData icon;
  final Color iconColor;
  final String label;
  final String value;
  final String? subtitle;
  final Color? valueColor;
  final bool valueMuted;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return AppCard(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 28,
                height: 28,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: iconColor.withValues(alpha: 0.16),
                ),
                child: Icon(icon, size: 16, color: iconColor),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13,
                    height: 18 / 13,
                    fontWeight: FontWeight.w600,
                    color: colors.textSecondary,
                    fontFamily: AppFonts.nunito,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 18,
              height: 24 / 18,
              fontWeight: FontWeight.w800,
              color:
                  valueMuted
                      ? colors.textMuted
                      : (valueColor ?? colors.textPrimary),
              fontFamily: AppFonts.nunito,
            ),
          ),
          if (subtitle != null)
            Text(
              subtitle!,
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
    );
  }
}

class _QuickIcon extends StatelessWidget {
  const _QuickIcon({required this.icon, required this.color});

  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 40,
      height: 40,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color.withValues(alpha: 0.16),
      ),
      child: Icon(icon, color: color, size: 22),
    );
  }
}
