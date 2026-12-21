import "package:flutter/material.dart";
import "package:home_manager/core/domain/month_clamp.dart";
import "package:home_manager/core/domain/mvp_format.dart";
import "package:home_manager/core/format/vnd_format.dart";
import "package:home_manager/core/format/vnd_input_formatter.dart";
import "package:home_manager/core/l10n/strings.dart";
import "package:home_manager/core/models/expense.dart";
import "package:home_manager/core/models/home.dart";
import "package:home_manager/core/services/expense_service.dart";
import "package:home_manager/core/theme/app_color_scheme.dart";
import "package:home_manager/core/theme/app_spacing.dart";
import "package:home_manager/core/theme/app_theme.dart";
import "package:home_manager/features/expenses/expense_category_style.dart";
import "package:home_manager/features/shared/app_sheet.dart";
import "package:home_manager/features/shared/app_toast.dart";
import "package:home_manager/features/shared/datetime_picker.dart";
import "package:home_manager/features/shell/mvp_chrome.dart";
import "package:intl/intl.dart";

Future<void> showMvpExpenseSheet({
  required BuildContext context,
  required Home home,
  required ExpenseService expenses,
  required List<ExpenseCategory> categories,
  required List<HomeMember> members,
  required String currentUserId,
  Expense? existing,
  required VoidCallback onSaved,
}) {
  return showAppSheet<void>(
    context: context,
    builder: (context) {
      return _MvpExpenseSheet(
        home: home,
        expenses: expenses,
        categories: categories,
        members: members,
        currentUserId: currentUserId,
        existing: existing,
        onSaved: onSaved,
      );
    },
  );
}

class _MvpExpenseSheet extends StatefulWidget {
  const _MvpExpenseSheet({
    required this.home,
    required this.expenses,
    required this.categories,
    required this.members,
    required this.currentUserId,
    required this.onSaved,
    this.existing,
  });

  final Home home;
  final ExpenseService expenses;
  final List<ExpenseCategory> categories;
  final List<HomeMember> members;
  final String currentUserId;
  final Expense? existing;
  final VoidCallback onSaved;

  @override
  State<_MvpExpenseSheet> createState() => _MvpExpenseSheetState();
}

class _MvpExpenseSheetState extends State<_MvpExpenseSheet> {
  late final TextEditingController _amount;
  late final TextEditingController _note;
  late String _categoryId;
  late String _paidBy;
  late DateTime _date;
  String? _error;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final existing = widget.existing;
    _amount = TextEditingController(
      text: existing == null ? "" : VndFormat.input(existing.amountVnd),
    );
    _note = TextEditingController(text: existing?.note ?? "");
    _categoryId =
        existing?.categoryId ??
        (widget.categories.isEmpty ? "" : widget.categories.first.id);
    _paidBy = existing?.paidBy ?? widget.currentUserId;
    _date = existing?.expenseDate ?? today();
  }

  @override
  void dispose() {
    _amount.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final money = VndFormat.parse(_amount.text);
    if (money == null || money <= 0) {
      setState(() => _error = S.invalidExpenseAmount);
      return;
    }
    if (_categoryId.isEmpty) {
      setState(() => _error = S.category);
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final note = _note.text.trim().isEmpty ? null : _note.text.trim();
      if (widget.existing == null) {
        await widget.expenses.insert(
          homeId: widget.home.id,
          categoryId: _categoryId,
          paidBy: _paidBy,
          amountVnd: money,
          expenseDate: _date,
          note: note,
        );
      } else {
        await widget.expenses.update(
          id: widget.existing!.id,
          categoryId: _categoryId,
          paidBy: _paidBy,
          amountVnd: money,
          expenseDate: _date,
          note: note,
          receiptPhotoPath: widget.existing!.receiptPhotoPath,
        );
      }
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
      await widget.expenses.delete(existing.id);
      if (!mounted) return;
      popWithAppToast(context, S.deleteThisExpense, then: widget.onSaved);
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
                    editing ? S.editExpense : S.addExpense,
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
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: colors.textPrimary,
                fontFamily: AppFonts.nunito,
              ),
              decoration: InputDecoration(
                suffixText: "đ",
                filled: true,
                fillColor: colors.bgElevated,
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: colors.accent),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: colors.accent, width: 1.5),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              S.category,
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
                for (final cat in widget.categories)
                  _CategoryChip(
                    category: cat,
                    selected: cat.id == _categoryId,
                    onTap: () => setState(() => _categoryId = cat.id),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              S.whoPaid,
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
                  _PersonChip(
                    label: firstName(
                      member.displayName ?? member.email,
                      fallback: "?",
                    ),
                    selected: member.userId == _paidBy,
                    onTap: () => setState(() => _paidBy = member.userId),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              S.dayLabel,
              style: TextStyle(
                color: colors.textSecondary,
                fontFamily: AppFonts.nunito,
              ),
            ),
            const SizedBox(height: 6),
            InkWell(
              onTap: () async {
                final picked = await showAppDatePicker(
                  context: context,
                  initialDate: _date,
                );
                if (picked != null) setState(() => _date = picked);
              },
              borderRadius: BorderRadius.circular(12),
              child: Container(
                height: 48,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: colors.bgElevated,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: colors.border),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.calendar_today_outlined,
                      color: colors.textMuted,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        DateFormat("dd/MM/yyyy").format(_date),
                        style: TextStyle(
                          color: colors.textPrimary,
                          fontFamily: AppFonts.nunito,
                        ),
                      ),
                    ),
                    if (sameDay(_date, today()))
                      Text(
                        S.todayLabel,
                        style: TextStyle(
                          color: colors.accent,
                          fontWeight: FontWeight.w700,
                          fontFamily: AppFonts.nunito,
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              S.noteLabel,
              style: TextStyle(
                color: colors.textSecondary,
                fontFamily: AppFonts.nunito,
              ),
            ),
            const SizedBox(height: 6),
            TextField(
              controller: _note,
              style: TextStyle(
                color: colors.textPrimary,
                fontFamily: AppFonts.nunito,
              ),
              decoration: InputDecoration(
                filled: true,
                fillColor: colors.bgElevated,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            if (_error != null) ...[
              const SizedBox(height: 8),
              Text(_error!, style: TextStyle(color: colors.error)),
            ],
            const SizedBox(height: 16),
            MvpPrimaryButton(
              label: editing ? S.saveChanges : S.addExpense,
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
                    S.deleteThisExpense,
                    style: TextStyle(
                      color: colors.error,
                      fontWeight: FontWeight.w700,
                      fontFamily: AppFonts.nunito,
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(color: colors.error),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(
                        AppSpacing.inputRadius,
                      ),
                    ),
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

class _CategoryChip extends StatelessWidget {
  const _CategoryChip({
    required this.category,
    required this.selected,
    required this.onTap,
  });

  final ExpenseCategory category;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final tint = colors.categoryColor(category.colorKey);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        height: 44,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? colors.accent : colors.border,
            width: selected ? 1.5 : 1,
          ),
          color: selected ? colors.accentTint : colors.bgElevated,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            ExpenseCategoryIcon(
              iconKey: category.iconKey,
              size: 18,
              color: selected ? colors.accent : tint,
            ),
            const SizedBox(width: 6),
            Text(
              category.name,
              style: TextStyle(
                fontWeight: FontWeight.w700,
                color: selected ? colors.accent : colors.textPrimary,
                fontFamily: AppFonts.nunito,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PersonChip extends StatelessWidget {
  const _PersonChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        height: 44,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected ? colors.accent : colors.border,
            width: selected ? 1.5 : 1,
          ),
          color: selected ? colors.accentTint : colors.bgElevated,
        ),
        child: Center(
          widthFactor: 1,
          child: Text(
            label,
            style: TextStyle(
              fontWeight: FontWeight.w700,
              color: selected ? colors.accent : colors.textPrimary,
              fontFamily: AppFonts.nunito,
            ),
          ),
        ),
      ),
    );
  }
}
