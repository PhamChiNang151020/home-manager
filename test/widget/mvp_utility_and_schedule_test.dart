import "package:flutter/material.dart";
import "package:flutter_test/flutter_test.dart";
import "package:home_manager/core/l10n/strings.dart";
import "package:home_manager/core/models/electricity_period.dart";
import "package:home_manager/core/models/home.dart";
import "package:home_manager/core/models/tracking_mode.dart";
import "package:home_manager/core/models/water_period.dart";
import "package:home_manager/core/services/app_services.dart";
import "package:home_manager/core/services/electricity_service.dart";
import "package:home_manager/core/services/home_service.dart";
import "package:home_manager/core/services/water_service.dart";
import "package:home_manager/core/theme/app_theme.dart";
import "package:home_manager/features/settings/mvp_schedule_page.dart";
import "package:home_manager/features/utilities/mvp_utility_page.dart";
import "package:mocktail/mocktail.dart";

import "../support/mock_supabase.dart";

class _MockElectricity extends Mock implements ElectricityService {}

class _MockWater extends Mock implements WaterService {}

class _MockPhotos extends Mock implements BillPhotoService {}

class _MockHomes extends Mock implements HomeService {}

const _meterHome = Home(
  id: "h1",
  name: "Nhà Minh & Lan",
  trackingMode: TrackingMode.meter,
  kwhRate: 3000,
  createdBy: "u1",
  myRole: "owner",
  photoDueDay: 15,
  paydayDay: 5,
);

const _invoiceHome = Home(
  id: "h2",
  name: "Nhà ba mẹ",
  trackingMode: TrackingMode.invoice,
  kwhRate: 0,
  createdBy: "u1",
  myRole: "owner",
);

void main() {
  late _MockElectricity electricity;
  late _MockWater water;
  late _MockPhotos photos;
  late _MockHomes homes;

  setUpAll(() {
    registerFallbackValue(DateTime(2026, 12));
  });

  setUp(() {
    electricity = _MockElectricity();
    water = _MockWater();
    photos = _MockPhotos();
    homes = _MockHomes();
    when(
      () => electricity.list(any(), limit: any(named: "limit")),
    ).thenAnswer((_) async => <ElectricityPeriod>[]);
    when(
      () => water.list(any(), limit: any(named: "limit")),
    ).thenAnswer((_) async => <WaterPeriod>[]);
    when(() => photos.signedUrl(any())).thenAnswer((_) async => null);
  });

  AppServices services() {
    return AppServices(
      MockSupabaseClient(),
      electricity: electricity,
      water: water,
      photos: photos,
      homes: homes,
    );
  }

  testWidgets("meter home shows chỉ số fields and read-only mode indicator", (
    tester,
  ) async {
    tester.view.physicalSize = const Size(393, 852);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.build(),
        themeMode: ThemeMode.dark,
        home: MvpUtilityPage(
          kind: MvpUtilityKind.electricity,
          home: _meterHome,
          services: services(),
          tabIndex: 0,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text(S.oldKwh), findsOneWidget);
    expect(find.text(S.newKwhLabel), findsOneWidget);
    expect(find.text(S.byMeter), findsOneWidget);
    expect(find.text(S.enterAmount), findsOneWidget);
    expect(find.text(S.saveElectricityBill), findsOneWidget);

    await tester.tap(find.text(S.enterAmount), warnIfMissed: false);
    await tester.pump();
    expect(find.text(S.oldKwh), findsOneWidget);
    expect(find.text(S.amountLabel), findsNothing);

    await tester.tap(find.text(S.saveElectricityBill));
    await tester.pump();
    expect(find.text(S.firstPeriodHint), findsOneWidget);
  });

  testWidgets("invoice home shows amount form without meter fields", (
    tester,
  ) async {
    tester.view.physicalSize = const Size(393, 852);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.build(),
        themeMode: ThemeMode.dark,
        home: MvpUtilityPage(
          kind: MvpUtilityKind.water,
          home: _invoiceHome,
          services: services(),
          tabIndex: 0,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text(S.waterAmount), findsOneWidget);
    expect(find.text(S.invoiceAmountHint), findsOneWidget);
    expect(find.text(S.oldM3), findsNothing);
    expect(find.text(S.byMeter), findsOneWidget);
    expect(find.text(S.enterAmount), findsOneWidget);

    await tester.tap(find.text(S.byMeter), warnIfMissed: false);
    await tester.pump();
    expect(find.text(S.oldM3), findsNothing);
    expect(find.text(S.waterAmount), findsOneWidget);
  });

  testWidgets("schedule page has day toggles and no 08:00 clock", (
    tester,
  ) async {
    tester.view.physicalSize = const Size(393, 852);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.build(),
        themeMode: ThemeMode.dark,
        home: MvpSchedulePage(
          home: _meterHome,
          homesApi: homes,
          onChanged: () {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text(S.schedulePhotoTitle), findsOneWidget);
    expect(find.text(S.dayOfMonthLabel(15)), findsOneWidget);
    expect(find.text("08:00"), findsNothing);
    expect(find.text(S.scheduleFooter), findsOneWidget);
  });

  testWidgets("turning a reminder off writes null through updateReminderDays", (
    tester,
  ) async {
    tester.view.physicalSize = const Size(393, 852);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    when(
      () => homes.updateReminderDays(
        homeId: any(named: "homeId"),
        photoDueDay: any(named: "photoDueDay"),
        paydayDay: any(named: "paydayDay"),
        remindDay: any(named: "remindDay"),
      ),
    ).thenAnswer((_) async {});

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.build(),
        themeMode: ThemeMode.dark,
        home: MvpSchedulePage(
          home: _meterHome,
          homesApi: homes,
          onChanged: () {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byType(Switch).first);
    await tester.pumpAndSettle();

    verify(
      () => homes.updateReminderDays(
        homeId: "h1",
        photoDueDay: null,
        paydayDay: 5,
        remindDay: null,
      ),
    ).called(1);
  });
}
