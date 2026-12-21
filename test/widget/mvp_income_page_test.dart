import "package:flutter/material.dart";
import "package:flutter_test/flutter_test.dart";
import "package:home_manager/core/l10n/strings.dart";
import "package:home_manager/core/models/home.dart";
import "package:home_manager/core/models/income.dart";
import "package:home_manager/core/models/tracking_mode.dart";
import "package:home_manager/core/services/app_services.dart";
import "package:home_manager/core/services/home_service.dart";
import "package:home_manager/core/services/income_service.dart";
import "package:home_manager/core/theme/app_theme.dart";
import "package:home_manager/features/income/mvp_income_page.dart";
import "package:mocktail/mocktail.dart";

import "../support/mock_supabase.dart";

class _MockIncomeService extends Mock implements IncomeService {}

class _MockHomeService extends Mock implements HomeService {}

const _home = Home(
  id: "h1",
  name: "Nhà Minh & Lan",
  trackingMode: TrackingMode.meter,
  kwhRate: 3500,
  createdBy: "u1",
);

void main() {
  late _MockIncomeService incomes;
  late _MockHomeService homes;

  setUpAll(() {
    registerFallbackValue(DateTime(2026, 12));
  });

  setUp(() {
    incomes = _MockIncomeService();
    homes = _MockHomeService();
    when(() => homes.listMembers(any())).thenAnswer(
      (_) async => [
        const HomeMember(userId: "u1", role: "owner", displayName: "Minh"),
        const HomeMember(userId: "u2", role: "member", displayName: "Lan"),
      ],
    );
  });

  AppServices services() {
    return AppServices(MockSupabaseClient(), incomes: incomes, homes: homes);
  }

  testWidgets("income page lists month total and payer names", (tester) async {
    tester.view.physicalSize = const Size(393, 852);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    when(
      () => incomes.list(
        any(),
        month: any(named: "month"),
        limit: any(named: "limit"),
      ),
    ).thenAnswer(
      (_) async => [
        Income(
          id: "i1",
          homeId: "h1",
          userId: "u2",
          amountVnd: 800000,
          incomeMonth: DateTime(2026, 12),
          createdAt: DateTime(2026, 12, 12),
          source: "Bán đồ cũ",
          displayName: "Lan",
        ),
        Income(
          id: "i2",
          homeId: "h1",
          userId: "u1",
          amountVnd: 18500000,
          incomeMonth: DateTime(2026, 12),
          createdAt: DateTime(2026, 12, 5),
          source: "Lương Minh",
          displayName: "Minh",
        ),
      ],
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.build(),
        themeMode: ThemeMode.dark,
        home: MvpIncomePage(
          home: _home,
          services: services(),
          currentUserId: "u1",
          tabIndex: 0,
          now: DateTime(2026, 12, 21),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text(S.income), findsOneWidget);
    expect(find.text("19.300.000đ"), findsOneWidget);
    expect(find.text("Bán đồ cũ"), findsOneWidget);
    expect(find.text("Lương Minh"), findsOneWidget);
    expect(find.text("Lan"), findsOneWidget);
    expect(find.text(S.addIncomeCta), findsOneWidget);
  });
}
