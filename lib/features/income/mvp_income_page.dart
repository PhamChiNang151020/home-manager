import "package:flutter/material.dart";
import "package:home_manager/core/domain/month_clamp.dart";
import "package:home_manager/core/domain/mvp_format.dart";
import "package:home_manager/core/format/vnd_format.dart";
import "package:home_manager/core/format/vnd_input_formatter.dart";
import "package:home_manager/core/l10n/strings.dart";
import "package:home_manager/core/logging/app_log.dart";
import "package:home_manager/core/models/home.dart";
import "package:home_manager/core/models/income.dart";
import "package:home_manager/core/services/app_services.dart";
import "package:home_manager/core/services/income_service.dart";
import "package:home_manager/core/theme/app_color_scheme.dart";
import "package:home_manager/core/theme/app_icons.dart";
import "package:home_manager/core/theme/app_spacing.dart";
import "package:home_manager/core/theme/app_theme.dart";
import "package:home_manager/features/shared/app_card.dart";
import "package:home_manager/features/shared/app_sheet.dart";
import "package:home_manager/features/shared/app_toast.dart";
import "package:home_manager/features/shared/empty_state_view.dart";
import "package:home_manager/features/shared/error_view.dart";
import "package:home_manager/features/shared/loading_view.dart";
import "package:home_manager/features/shared/month_stepper.dart";
import "package:home_manager/features/shell/mvp_chrome.dart";

class MvpIncomePage extends StatefulWidget {
  const MvpIncomePage({
    super.key,
    required this.home,
    required this.services,
    required this.currentUserId,
    required this.tabIndex,
    this.now,
  });

  final Home home;
  final AppServices services;
  final String currentUserId;
  final int tabIndex;
  final DateTime? now;

  @override
  State<MvpIncomePage> createState() => _MvpIncomePageState();
}

class _MvpIncomePageState extends State<MvpIncomePage> {
  late DateTime _month;
  List<Income> _items = [];
  List<HomeMember> _members = [];
  bool _loading = true;
  bool _failed = false;

  @override
  void initState() {
    super.initState();
    _month = currentMonth(widget.now);
    _load();
  }

  @override
  void didUpdateWidget(covariant MvpIncomePage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.home.id != widget.home.id) {
      _items = [];
      _members = [];
      _load();
    }
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _failed = false;
    });
    try {
      final results = await Future.wait<Object>([
        widget.services.incomes.list(
          widget.home.id,
          month: _month,
          limit: mvpListLimit,
        ),
        widget.services.homes.listMembers(widget.home.id),
      ]);
      if (!mounted) return;
      setState(() {
        _items = results[0] as List<Income>;
        _members = results[1] as List<HomeMember>;
        _loading = false;
      });
    } catch (e, st) {
      AppLog.e("income load failed", error: e, stackTrace: st);
      if (!mounted) return;
      setState(() {
        _failed = true;
        _loading = false;
      });
    }
  }

  Future<void> _openSheet({Income? existing}) async {
    await showAppSheet<void>(
      context: context,
      builder: (context) {
        return _IncomeSheet(
          home: widget.home,
          incomes: widget.services.incomes,
          members: _members,
          currentUserId: widget.currentUserId,
          month: _month,
          existing: existing,
          onSaved: _load,
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final total = _items.fold<double>(0, (sum, i) => sum + i.amountVnd);
    final groups = groupByDay<Income>(
      items: _items,
      dateOf: (i) => i.createdAt.toLocal(),
      amountOf: (i) => i.amountVnd,
    );
    return MvpPushedScaffold(
      title: S.income,
      subtitle: widget.home.name,
      tabIndex: widget.tabIndex,
      onTabSelected: (_) {},
      body: Column(
        children: [
          MonthStepper(
            month: _month,
            onChanged: (month) {
              setState(() => _month = month);
              _load();
            },
          ),
          Text(
            S.totalIncomeMonth(_month.month),
            style: TextStyle(
              fontSize: 13,
              color: colors.textSecondary,
              fontFamily: AppFonts.nunito,
            ),
          ),
          Text(
            VndFormat.dong(total),
            style: TextStyle(
              fontSize: 28,
              height: 36 / 28,
              fontWeight: FontWeight.w800,
              color: colors.success,
              fontFamily: AppFonts.nunito,
            ),
          ),
          const SizedBox(height: 12),
          Expanded(child: _list(groups)),
          Padding(
            padding: const EdgeInsets.only(bottom: 12, top: 8),
            child: MvpAddFab(label: S.addIncomeCta, onPressed: _openSheet),
          ),
        ],
      ),
    );
  }

  Widget _list(List<DayGroup<Income>> groups) {
    if (_loading && _items.isEmpty) return const LoadingView();
    if (_failed && _items.isEmpty) {
      return ErrorView(
        message: S.loadFailedTitle,
        description: S.loadFailedHint,
        onRetry: _load,
      );
    }
    if (_items.isEmpty) {
      return Align(
        alignment: Alignment.topCenter,
        child: EmptyStateView(
          message: S.noIncomeYet,
          description: S.noIncomeMonthHint(_month.month, _month.year),
          icon: Icons.payments_outlined,
        ),
      );
    }
    return ListView.builder(
      itemCount: groups.length,
      itemBuilder: (context, index) {
        final group = groups[index];
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      weekdayDayLabel(group.day),
                      style: TextStyle(
                        color: context.appColors.textSecondary,
                        fontWeight: FontWeight.w600,
                        fontFamily: AppFonts.nunito,
                      ),
                    ),
                  ),
                  Text(
                    VndFormat.dong(group.total),
                    style: TextStyle(
                      color: context.appColors.textMuted,
                      fontFamily: AppFonts.nunito,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              AppCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    for (var i = 0; i < group.items.length; i++) ...[
                      _IncomeRow(
                        income: group.items[i],
                        onTap: () => _openSheet(existing: group.items[i]),
                      ),
                      if (i != group.items.length - 1)
                        Divider(
                          height: 1,
                          indent: 64,
                          color: context.appColors.divider,
                        ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _IncomeRow extends StatelessWidget {
  const _IncomeRow({required this.income, required this.onTap});

  final Income income;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final title =
        (income.source != null && income.source!.trim().isNotEmpty)
            ? income.source!.trim()
            : S.salary;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: colors.successTint,
              ),
              child: Icon(AppIcons.income, color: colors.success, size: 20),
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
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: colors.textPrimary,
                      fontFamily: AppFonts.nunito,
                    ),
                  ),
                  Text(
                    firstName(income.displayName),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12,
                      color: colors.textMuted,
                      fontFamily: AppFonts.nunito,
                    ),
                  ),
                ],
              ),
            ),
            Text(
              VndFormat.dong(income.amountVnd),
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: colors.success,
                fontFamily: AppFonts.nunito,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _IncomeSheet extends StatefulWidget {
  const _IncomeSheet({
    required this.home,
    required this.incomes,
    required this.members,
    required this.currentUserId,
    required this.month,
    required this.onSaved,
    this.existing,
  });

  final Home home;
  final IncomeService incomes;
  final List<HomeMember> members;
  final String currentUserId;
  final DateTime month;
  final Income? existing;
  final VoidCallback onSaved;

  @override
  State<_IncomeSheet> createState() => _IncomeSheetState();
}

class _IncomeSheetState extends State<_IncomeSheet> {
  late final TextEditingController _amount;
  late final TextEditingController _source;
  late String _userId;
  String? _error;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    _amount = TextEditingController(
      text: existing == null ? "" : VndFormat.input(existing.amountVnd),
    );
    _source = TextEditingController(text: existing?.source ?? S.salary);
    _userId = existing?.userId ?? widget.currentUserId;
  }

  @override
  void dispose() {
    _amount.dispose();
    _source.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final money = VndFormat.parse(_amount.text);
    if (money == null || money <= 0) {
      setState(() => _error = S.invalidAmount);
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await widget.incomes.upsert(
        homeId: widget.home.id,
        userId: _userId,
        incomeMonth: widget.month,
        amountVnd: money,
        source: _source.text.trim().isEmpty ? null : _source.text.trim(),
        note: widget.existing?.note,
      );
      if (!mounted) return;
      popWithAppToast(context, S.saveChanges, then: widget.onSaved);
    } catch (e) {
      if (mounted) setState(() => _error = "$e");
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _delete() async {
    final existing = widget.existing;
    if (existing == null) return;
    setState(() => _saving = true);
    try {
      await widget.incomes.delete(existing.id);
      if (!mounted) return;
      popWithAppToast(context, S.deleteThisIncome, then: widget.onSaved);
    } catch (e) {
      if (mounted) setState(() => _error = "$e");
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final editing = widget.existing != null;
    return Padding(
      padding: EdgeInsets.only(
        left: 16,
        right: 16,
        bottom: MediaQuery.viewInsetsOf(context).bottom + 16,
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    editing ? S.editIncome : S.addIncomeCta,
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: colors.textPrimary,
                      fontFamily: AppFonts.nunito,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
            Text(
              S.amountLabel,
              style: TextStyle(
                color: colors.textSecondary,
                fontFamily: AppFonts.nunito,
              ),
            ),
            const SizedBox(height: 6),
            TextField(
              controller: _amount,
              keyboardType: TextInputType.number,
              inputFormatters: [VndInputFormatter()],
              decoration: InputDecoration(
                suffixText: "đ",
                filled: true,
                fillColor: colors.bgElevated,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppSpacing.inputRadius),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              S.incomeTitle,
              style: TextStyle(
                color: colors.textSecondary,
                fontFamily: AppFonts.nunito,
              ),
            ),
            const SizedBox(height: 6),
            TextField(
              controller: _source,
              decoration: InputDecoration(
                filled: true,
                fillColor: colors.bgElevated,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppSpacing.inputRadius),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              S.whoReceived,
              style: TextStyle(
                color: colors.textSecondary,
                fontFamily: AppFonts.nunito,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final member in widget.members)
                  ChoiceChip(
                    label: Text(firstName(member.displayName ?? member.email)),
                    selected: member.userId == _userId,
                    onSelected: (_) => setState(() => _userId = member.userId),
                  ),
              ],
            ),
            if (_error != null) ...[
              const SizedBox(height: 8),
              Text(_error!, style: TextStyle(color: colors.error)),
            ],
            const SizedBox(height: 16),
            MvpPrimaryButton(
              label: editing ? S.saveChanges : S.addIncomeCta,
              onPressed: _saving ? null : _save,
            ),
            if (editing) ...[
              const SizedBox(height: 12),
              SizedBox(
                height: 48,
                child: OutlinedButton.icon(
                  onPressed: _saving ? null : _delete,
                  icon: Icon(Icons.delete_outline, color: colors.error),
                  label: Text(
                    S.deleteThisIncome,
                    style: TextStyle(
                      color: colors.error,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(color: colors.error),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
