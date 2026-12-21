import "package:flutter_test/flutter_test.dart";
import "package:home_manager/core/domain/mvp_format.dart";
import "package:home_manager/core/models/electricity_period.dart";
import "package:home_manager/core/models/expense.dart";
import "package:home_manager/core/models/income.dart";
import "package:home_manager/core/models/water_period.dart";
import "package:home_manager/core/services/app_services.dart";
import "package:home_manager/core/services/electricity_service.dart";
import "package:home_manager/core/services/expense_service.dart";
import "package:home_manager/core/services/income_service.dart";
import "package:home_manager/core/services/overview_service.dart";
import "package:home_manager/core/services/water_service.dart";
import "package:mocktail/mocktail.dart";

import "../support/mock_supabase.dart";

class _MockElectricity extends Mock implements ElectricityService {}

class _MockWater extends Mock implements WaterService {}

class _MockExpenses extends Mock implements ExpenseService {}

class _MockIncomes extends Mock implements IncomeService {}

void main() {
  late _MockElectricity electricity;
  late _MockWater water;
  late _MockExpenses expenses;
  late _MockIncomes incomes;

  setUpAll(() {
    registerFallbackValue(DateTime(2026, 12));
  });

  setUp(() {
    electricity = _MockElectricity();
    water = _MockWater();
    expenses = _MockExpenses();
    incomes = _MockIncomes();
  });

  test("loadMvp fetches current month in parallel with list limits", () async {
    when(() => electricity.list("h1", limit: 24)).thenAnswer(
      (_) async => [
        ElectricityPeriod(
          id: "e12",
          homeId: "h1",
          periodMonth: DateTime(2026, 12),
          amountVnd: 507000,
          recordedAt: DateTime(2026, 12, 15),
        ),
        ElectricityPeriod(
          id: "e11",
          homeId: "h1",
          periodMonth: DateTime(2026, 11),
          amountVnd: 441000,
          recordedAt: DateTime(2026, 11, 15),
        ),
      ],
    );
    when(() => water.list("h1", limit: 24)).thenAnswer(
      (_) async => [
        WaterPeriod(
          id: "w11",
          homeId: "h1",
          periodMonth: DateTime(2026, 11),
          amountVnd: 195000,
          recordedAt: DateTime(2026, 11, 15),
        ),
      ],
    );
    when(
      () => expenses.list(
        "h1",
        month: any(named: "month"),
        categoryId: any(named: "categoryId"),
        paidBy: any(named: "paidBy"),
        limit: mvpListLimit,
      ),
    ).thenAnswer(
      (_) async => [
        Expense(
          id: "x1",
          homeId: "h1",
          categoryId: "c1",
          paidBy: "u1",
          amountVnd: 185000,
          expenseDate: DateTime(2026, 12, 15),
          createdAt: DateTime(2026, 12, 15),
        ),
        Expense(
          id: "x2",
          homeId: "h1",
          categoryId: "c1",
          paidBy: "u1",
          amountVnd: 65000,
          expenseDate: DateTime(2026, 12, 14),
          createdAt: DateTime(2026, 12, 14),
        ),
      ],
    );
    when(
      () => incomes.list("h1", month: any(named: "month"), limit: mvpListLimit),
    ).thenAnswer(
      (_) async => [
        Income(
          id: "i1",
          homeId: "h1",
          userId: "u1",
          amountVnd: 18500000,
          incomeMonth: DateTime(2026, 12),
          createdAt: DateTime(2026, 12, 5),
        ),
      ],
    );

    final data = await OverviewService(
      AppServices(
        MockSupabaseClient(),
        electricity: electricity,
        water: water,
        expenses: expenses,
        incomes: incomes,
      ),
    ).loadMvp("h1", month: DateTime(2026, 12, 21));

    expect(data.currentElectricity?.amountVnd, 507000);
    expect(data.previousElectricity?.amountVnd, 441000);
    expect(data.currentWater, isNull);
    expect(data.previousWater?.amountVnd, 195000);
    expect(data.monthExpenses, 250000);
    expect(data.expenseCount, 2);
    expect(data.monthIncome, 18500000);
    expect(data.incomeCount, 1);

    verify(() => electricity.list("h1", limit: 24)).called(1);
    verify(() => water.list("h1", limit: 24)).called(1);
    verify(
      () => expenses.list(
        "h1",
        month: DateTime(2026, 12),
        categoryId: any(named: "categoryId"),
        paidBy: any(named: "paidBy"),
        limit: mvpListLimit,
      ),
    ).called(1);
    verify(
      () => incomes.list("h1", month: DateTime(2026, 12), limit: mvpListLimit),
    ).called(1);
  });
}
