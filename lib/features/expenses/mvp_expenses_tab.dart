import "package:flutter/material.dart";
import "package:home_manager/core/domain/month_clamp.dart";
import "package:home_manager/core/domain/mvp_format.dart";
import "package:home_manager/core/format/vnd_format.dart";
import "package:home_manager/core/l10n/strings.dart";
import "package:home_manager/core/logging/app_log.dart";
import "package:home_manager/core/models/expense.dart";
import "package:home_manager/core/models/home.dart";
import "package:home_manager/core/services/app_services.dart";
import "package:home_manager/core/theme/app_color_scheme.dart";
import "package:home_manager/core/theme/app_theme.dart";
import "package:home_manager/features/expenses/expense_category_style.dart";
import "package:home_manager/features/expenses/mvp_expense_sheet.dart";
import "package:home_manager/features/shared/app_card.dart";
import "package:home_manager/features/shared/empty_state_view.dart";
import "package:home_manager/features/shared/error_view.dart";
import "package:home_manager/features/shared/loading_view.dart";
import "package:home_manager/features/shared/month_stepper.dart";
import "package:home_manager/features/shell/mvp_chrome.dart";

class MvpExpensesTab extends StatefulWidget {
  const MvpExpensesTab({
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
  State<MvpExpensesTab> createState() => _MvpExpensesTabState();
}

class _MvpExpensesTabState extends State<MvpExpensesTab> {
  late DateTime _month;
  List<Expense> _items = [];
  List<ExpenseCategory> _categories = [];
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
  void didUpdateWidget(covariant MvpExpensesTab oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.home.id != widget.home.id) {
      _items = [];
      _categories = [];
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
        widget.services.expenses.list(
          widget.home.id,
          month: _month,
          limit: mvpListLimit,
        ),
        widget.services.expenses.listCategories(widget.home.id),
        widget.services.homes.listMembers(widget.home.id),
      ]);
      if (!mounted) return;
      setState(() {
        _items = results[0] as List<Expense>;
        _categories = results[1] as List<ExpenseCategory>;
        _members = results[2] as List<HomeMember>;
        _loading = false;
      });
    } catch (e, st) {
      AppLog.e("expenses load failed", error: e, stackTrace: st);
      if (!mounted) return;
      setState(() {
        _failed = true;
        _loading = false;
      });
    }
  }

  Future<void> _openSheet({Expense? existing}) async {
    await showMvpExpenseSheet(
      context: context,
      home: widget.home,
      expenses: widget.services.expenses,
      categories: _categories,
      members: _members,
      currentUserId: widget.currentUserId,
      existing: existing,
      onSaved: _load,
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final total = _items.fold<double>(0, (sum, e) => sum + e.amountVnd);
    final groups = groupByDay<Expense>(
      items: _items,
      dateOf: (e) => e.expenseDate,
      amountOf: (e) => e.amountVnd,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        MvpTabHeader(
          title: S.expenses,
          avatarLabel: widget.avatarLabel,
          onAvatarTap: widget.onOpenSettings,
        ),
        MonthStepper(
          month: _month,
          onChanged: (month) {
            setState(() => _month = month);
            _load();
          },
        ),
        Text(
          S.totalSpendMonth(_month.month),
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 13,
            color: colors.textSecondary,
            fontFamily: AppFonts.nunito,
          ),
        ),
        Text(
          VndFormat.dong(total),
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 28,
            height: 36 / 28,
            fontWeight: FontWeight.w800,
            color: colors.error,
            fontFamily: AppFonts.nunito,
          ),
        ),
        const SizedBox(height: 12),
        Expanded(child: _list(groups)),
        Padding(
          padding: const EdgeInsets.only(bottom: 12, top: 8),
          child: MvpAddFab(label: S.addExpense, onPressed: _openSheet),
        ),
      ],
    );
  }

  Widget _list(List<DayGroup<Expense>> groups) {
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
          message: S.noExpenseYet,
          description: S.noExpenseMonthHint(_month.month, _month.year),
          icon: Icons.receipt_long_outlined,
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
                      _ExpenseRow(
                        expense: group.items[i],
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

class _ExpenseRow extends StatelessWidget {
  const _ExpenseRow({required this.expense, required this.onTap});

  final Expense expense;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final cat = expense.category;
    final title =
        (expense.note != null && expense.note!.trim().isNotEmpty)
            ? expense.note!.trim()
            : (cat?.name ?? S.expenses);
    final who = firstName(expense.paidByName);
    final subtitle = "${cat?.name ?? S.category} · $who";
    final tint = colors.categoryColor(cat?.colorKey ?? "other");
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
                color: tint.withValues(alpha: 0.16),
              ),
              child: ExpenseCategoryIcon(
                iconKey: cat?.iconKey ?? "more_horiz",
                color: tint,
                size: 20,
              ),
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
                    subtitle,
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
              VndFormat.dong(expense.amountVnd),
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: colors.textPrimary,
                fontFamily: AppFonts.nunito,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
