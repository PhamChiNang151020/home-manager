import "package:flutter/material.dart";
import "package:home_manager/core/l10n/strings.dart";
import "package:home_manager/core/logging/app_log.dart";
import "package:home_manager/core/models/home.dart";
import "package:home_manager/core/services/home_service.dart";
import "package:home_manager/core/theme/app_color_scheme.dart";
import "package:home_manager/core/theme/app_spacing.dart";
import "package:home_manager/core/theme/app_theme.dart";
import "package:home_manager/features/shared/app_card.dart";
import "package:home_manager/features/shared/app_sheet.dart";
import "package:home_manager/features/shared/app_toast.dart";
import "package:home_manager/features/shell/mvp_chrome.dart";

class MvpSchedulePage extends StatefulWidget {
  const MvpSchedulePage({
    super.key,
    required this.home,
    required this.homesApi,
    required this.onChanged,
    this.tabIndex = 2,
  });

  final Home home;
  final HomeService homesApi;
  final VoidCallback onChanged;
  final int tabIndex;

  @override
  State<MvpSchedulePage> createState() => _MvpSchedulePageState();
}

class _MvpSchedulePageState extends State<MvpSchedulePage> {
  late int? _photo;
  late int? _payday;
  late int? _remind;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _photo = widget.home.photoDueDay;
    _payday = widget.home.paydayDay;
    _remind = widget.home.remindDay;
  }

  Future<void> _persist() async {
    if (!widget.home.isOwner) return;
    setState(() => _saving = true);
    try {
      await widget.homesApi.updateReminderDays(
        homeId: widget.home.id,
        photoDueDay: _photo,
        paydayDay: _payday,
        remindDay: _remind,
      );
      widget.onChanged();
    } catch (e, st) {
      AppLog.e("schedule save failed", error: e, stackTrace: st);
      if (mounted) showAppToast(context, S.errorGeneric);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _pickDay({
    required int current,
    required ValueChanged<int> onPicked,
  }) async {
    final picked = await showAppSheet<int>(
      context: context,
      builder: (context) {
        return SafeArea(
          child: SizedBox(
            height: 360,
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    S.pickDayOfMonth,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: context.appColors.textPrimary,
                      fontFamily: AppFonts.nunito,
                    ),
                  ),
                ),
                Expanded(
                  child: ListView.builder(
                    itemCount: 31,
                    itemBuilder: (context, index) {
                      final day = index + 1;
                      return ListTile(
                        title: Text(S.dayOfMonthLabel(day)),
                        selected: day == current,
                        onTap: () => Navigator.pop(context, day),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
    if (picked != null) onPicked(picked);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final owner = widget.home.isOwner;
    return MvpPushedScaffold(
      title: S.settingsSchedule,
      subtitle: S.scheduleSubtitle,
      tabIndex: widget.tabIndex,
      onTabSelected: (_) {},
      body: ListView(
        children: [
          _ScheduleCard(
            icon: Icons.photo_camera_outlined,
            iconColor: colors.accent,
            title: S.schedulePhotoTitle,
            hint: S.schedulePhotoHint,
            enabled: _photo != null,
            day: _photo ?? 15,
            canEdit: owner && !_saving,
            onToggle: (on) async {
              setState(() => _photo = on ? (_photo ?? 15) : null);
              await _persist();
            },
            onPickDay:
                () => _pickDay(
                  current: _photo ?? 15,
                  onPicked: (day) async {
                    setState(() => _photo = day);
                    await _persist();
                  },
                ),
          ),
          const SizedBox(height: 12),
          _ScheduleCard(
            icon: Icons.payments_outlined,
            iconColor: colors.success,
            title: S.schedulePaydayTitle,
            hint: S.schedulePaydayHint,
            enabled: _payday != null,
            day: _payday ?? 5,
            canEdit: owner && !_saving,
            onToggle: (on) async {
              setState(() => _payday = on ? (_payday ?? 5) : null);
              await _persist();
            },
            onPickDay:
                () => _pickDay(
                  current: _payday ?? 5,
                  onPicked: (day) async {
                    setState(() => _payday = day);
                    await _persist();
                  },
                ),
          ),
          const SizedBox(height: 12),
          _ScheduleCard(
            icon: Icons.event_available_outlined,
            iconColor: colors.textMuted,
            title: S.scheduleRemindTitle,
            hint: S.scheduleRemindHint,
            enabled: _remind != null,
            day: _remind ?? 28,
            canEdit: owner && !_saving,
            onToggle: (on) async {
              setState(() => _remind = on ? (_remind ?? 28) : null);
              await _persist();
            },
            onPickDay:
                () => _pickDay(
                  current: _remind ?? 28,
                  onPicked: (day) async {
                    setState(() => _remind = day);
                    await _persist();
                  },
                ),
          ),
          const SizedBox(height: 16),
          Text(
            S.scheduleFooter,
            style: TextStyle(
              fontSize: 12,
              color: colors.textMuted,
              fontFamily: AppFonts.nunito,
            ),
          ),
          if (!owner) ...[
            const SizedBox(height: 8),
            Text(
              S.roleOwnerOnly,
              style: TextStyle(color: colors.textSecondary),
            ),
          ],
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

class _ScheduleCard extends StatelessWidget {
  const _ScheduleCard({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.hint,
    required this.enabled,
    required this.day,
    required this.canEdit,
    required this.onToggle,
    required this.onPickDay,
  });

  final IconData icon;
  final Color iconColor;
  final String title;
  final String hint;
  final bool enabled;
  final int day;
  final bool canEdit;
  final ValueChanged<bool> onToggle;
  final VoidCallback onPickDay;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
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
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: enabled ? colors.textPrimary : colors.textMuted,
                    fontFamily: AppFonts.nunito,
                  ),
                ),
              ),
              Switch.adaptive(
                value: enabled,
                onChanged: canEdit ? onToggle : null,
                activeTrackColor: colors.accentFill,
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            hint,
            style: TextStyle(
              fontSize: 13,
              color: colors.textSecondary,
              fontFamily: AppFonts.nunito,
            ),
          ),
          const SizedBox(height: 12),
          InkWell(
            onTap: enabled && canEdit ? onPickDay : null,
            borderRadius: BorderRadius.circular(AppSpacing.inputRadius),
            child: Container(
              height: 48,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: colors.bgElevated,
                borderRadius: BorderRadius.circular(AppSpacing.inputRadius),
                border: Border.all(color: colors.border),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.calendar_today_outlined,
                    size: 18,
                    color: enabled ? colors.textMuted : colors.borderStrong,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      S.dayOfMonthLabel(day),
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: enabled ? colors.textPrimary : colors.textMuted,
                        fontFamily: AppFonts.nunito,
                      ),
                    ),
                  ),
                  Icon(
                    Icons.expand_more_rounded,
                    color: enabled ? colors.textMuted : colors.borderStrong,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
