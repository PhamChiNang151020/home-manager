import "package:flutter/material.dart";
import "package:flutter_test/flutter_test.dart";
import "package:home_manager/core/l10n/strings.dart";
import "package:home_manager/core/models/expense.dart";
import "package:home_manager/core/models/home.dart";
import "package:home_manager/core/models/tracking_mode.dart";
import "package:home_manager/core/services/app_services.dart";
import "package:home_manager/core/services/expense_service.dart";
import "package:home_manager/core/services/home_service.dart";
import "package:home_manager/core/theme/app_theme.dart";
import "package:home_manager/features/expenses/mvp_expenses_tab.dart";
import "package:mocktail/mocktail.dart";

import "../support/mock_supabase.dart";

class _MockExpenseService extends Mock implements ExpenseService {}

class _MockHomeService extends Mock implements HomeService {}

const _home = Home(
  id: "h1",
  name: "Nhà Minh & Lan",
  trackingMode: TrackingMode.meter,
  kwhRate: 3500,
  createdBy: "u1",
);

final _food = ExpenseCategory(
  id: "c1",
  homeId: "h1",
  name: "Ăn uống",
  iconKey: "restaurant",
  colorKey: "food",
  isDefault: true,
);

final _item = Expense(
  id: "x1",
  homeId: "h1",
  categoryId: "c1",
  paidBy: "u2",
  amountVnd: 185000,
  expenseDate: DateTime(2026, 12, 15),
  createdAt: DateTime(2026, 12, 15),
  note: "Chợ sáng",
  category: _food,
  paidByName: "Lan",
);

void main() {
  late _MockExpenseService expenses;
  late _MockHomeService homes;

  setUpAll(() {
    registerFallbackValue(DateTime(2026, 12));
  });

  setUp(() {
    expenses = _MockExpenseService();
    homes = _MockHomeService();
    when(() => homes.listMembers(any())).thenAnswer(
      (_) async => [
        const HomeMember(userId: "u1", role: "owner", displayName: "Minh"),
        const HomeMember(userId: "u2", role: "member", displayName: "Lan"),
      ],
    );
    when(() => expenses.listCategories(any())).thenAnswer((_) async => [_food]);
  });

  AppServices services() {
    return AppServices(MockSupabaseClient(), expenses: expenses, homes: homes);
  }

  testWidgets("empty month shows mockup 12 copy", (tester) async {
    tester.view.physicalSize = const Size(393, 852);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    when(
      () => expenses.list(
        any(),
        month: any(named: "month"),
        categoryId: any(named: "categoryId"),
        paidBy: any(named: "paidBy"),
        limit: any(named: "limit"),
      ),
    ).thenAnswer((_) async => []);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.build(),
        themeMode: ThemeMode.dark,
        home: Scaffold(
          body: MvpExpensesTab(
            home: _home,
            services: services(),
            currentUserId: "u1",
            avatarLabel: "Minh",
            now: DateTime(2026, 8, 10),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text(S.noExpenseYet), findsOneWidget);
    expect(find.textContaining("Tháng 8/2026"), findsOneWidget);
    expect(find.text(S.addExpense), findsWidgets);
  });

  testWidgets("lists note, category and payer", (tester) async {
    tester.view.physicalSize = const Size(393, 852);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    when(
      () => expenses.list(
        any(),
        month: any(named: "month"),
        categoryId: any(named: "categoryId"),
        paidBy: any(named: "paidBy"),
        limit: any(named: "limit"),
      ),
    ).thenAnswer((_) async => [_item]);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.build(),
        themeMode: ThemeMode.dark,
        home: Scaffold(
          body: MvpExpensesTab(
            home: _home,
            services: services(),
            currentUserId: "u1",
            avatarLabel: "Minh",
            now: DateTime(2026, 12, 21),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text("Chợ sáng"), findsOneWidget);
    expect(find.text("Ăn uống · Lan"), findsOneWidget);
    expect(find.text("185.000đ"), findsWidgets);
    expect(find.text("2.810.000đ"), findsNothing);

    await tester.tap(find.text("Chợ sáng"));
    await tester.pumpAndSettle();
    expect(find.text(S.editExpense), findsOneWidget);
    expect(find.text(S.whoPaid), findsOneWidget);
    expect(find.text("Minh"), findsOneWidget);
    expect(find.text("Lan"), findsWidgets);
    expect(find.text(S.deleteThisExpense), findsOneWidget);
  });
}
