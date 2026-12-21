import "package:flutter/material.dart";
import "package:flutter_test/flutter_test.dart";
import "package:home_manager/core/l10n/strings.dart";
import "package:home_manager/core/models/electricity_period.dart";
import "package:home_manager/core/models/home.dart";
import "package:home_manager/core/models/tracking_mode.dart";
import "package:home_manager/core/models/water_period.dart";
import "package:home_manager/core/services/app_services.dart";
import "package:home_manager/core/services/overview_service.dart";
import "package:home_manager/core/theme/app_theme.dart";
import "package:home_manager/features/shell/mvp_tab_pages.dart";

import "../support/mock_supabase.dart";

const _home = Home(
  id: "h1",
  name: "Nhà Minh & Lan",
  trackingMode: TrackingMode.meter,
  kwhRate: 3000,
  createdBy: "u1",
  myRole: "owner",
  photoDueDay: 15,
  paydayDay: 5,
);

MvpOverviewData _data() {
  return MvpOverviewData(
    currentElectricity: null,
    previousElectricity: ElectricityPeriod(
      id: "e11",
      homeId: "h1",
      periodMonth: DateTime(2026, 11),
      amountVnd: 441000,
      recordedAt: DateTime(2026, 11, 15),
    ),
    currentWater: null,
    previousWater: WaterPeriod(
      id: "w11",
      homeId: "h1",
      periodMonth: DateTime(2026, 11),
      amountVnd: 195000,
      recordedAt: DateTime(2026, 11, 15),
    ),
    monthExpenses: 2810000,
    expenseCount: 5,
    monthIncome: 31300000,
    incomeCount: 3,
  );
}

void main() {
  testWidgets("overview shows month cards, quick links, and photo banner", (
    tester,
  ) async {
    tester.view.physicalSize = const Size(393, 852);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.build(),
        themeMode: ThemeMode.dark,
        home: Scaffold(
          body: OverviewTabPage(
            home: _home,
            services: AppServices(MockSupabaseClient()),
            avatarLabel: "Minh",
            currentUserId: "u1",
            now: DateTime(2026, 12, 15),
            loadOverview: (_) async => _data(),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text(S.overview), findsOneWidget);
    expect(find.text("Nhà Minh & Lan · Tháng 12/2026"), findsOneWidget);
    expect(find.text(S.bannerPhotoTitle), findsOneWidget);
    expect(find.text(S.notEntered), findsNWidgets(2));
    expect(find.text("2.810.000đ"), findsOneWidget);
    expect(find.text("31.300.000đ"), findsWidgets);
    expect(find.text(S.quickOpen), findsOneWidget);
    expect(find.text(S.netWorth), findsNothing);
    expect(find.text(S.tabWallet), findsNothing);
  });
}
