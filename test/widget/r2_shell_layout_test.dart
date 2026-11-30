import "dart:ui" as ui;

import "package:flutter/material.dart";
import "package:flutter/rendering.dart";
import "package:flutter_test/flutter_test.dart";
import "package:home_manager/core/l10n/strings.dart";
import "package:home_manager/core/theme/app_color_scheme.dart";
import "package:home_manager/core/theme/app_theme.dart";
import "package:home_manager/core/theme/mobile_viewport.dart";
import "package:home_manager/features/shared/app_toast.dart";
import "package:home_manager/features/shared/avatar_button.dart";
import "package:home_manager/features/shared/error_view.dart";
import "package:home_manager/features/shell/app_bottom_nav.dart";

import "../support/shots.dart";

Widget _shellFrame({
  required double padTop,
  required double padBottom,
  required int badgeCount,
  required Widget body,
  VoidCallback? onAvatar,
}) {
  return MaterialApp(
    theme: AppTheme.build(),
    themeMode: ThemeMode.dark,
    home: RepaintBoundary(
      key: const ValueKey("shot"),
      child: MediaQuery(
        data: MediaQueryData(
          size: const Size(393, 852),
          padding: EdgeInsets.only(top: padTop, bottom: padBottom),
          viewPadding: EdgeInsets.only(top: padTop, bottom: padBottom),
          textScaler: TextScaler.noScaling,
        ),
        child: Scaffold(
          appBar: AppBar(
            title: const Text(S.overview),
            actions: [
              Padding(
                padding: const EdgeInsets.only(right: 4),
                child: AvatarButton(
                  key: const ValueKey("shell-avatar"),
                  label: "N",
                  onPressed: onAvatar ?? () {},
                ),
              ),
            ],
          ),
          body: MobileViewport(child: body),
          bottomNavigationBar: AppBottomNav(
            tabIndex: 0,
            onTabSelected: (_) {},
            onQuickAdd: () {},
            notificationBadge: badgeCount,
          ),
        ),
      ),
    ),
  );
}

Future<void> _maybeShot(WidgetTester tester, String name) async {
  if (!shouldCaptureShots) return;
  FocusManager.instance.primaryFocus?.unfocus();
  await tester.pump();
  final boundary = tester.renderObject<RenderRepaintBoundary>(
    find.byKey(const ValueKey("shot")),
  );
  final bytes = await tester.runAsync(() async {
    final image = await boundary.toImage(pixelRatio: 1);
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    return data!.buffer.asUint8List();
  });
  writeShotBytes("$name.png", bytes!);
}

Rect _toastMaterialRect(WidgetTester tester) {
  return tester.getRect(
    find.descendant(of: find.byType(SnackBar), matching: find.byType(Material)).first,
  );
}

Rect _decoratedNavRect(WidgetTester tester) {
  return tester.getRect(
    find.descendant(
      of: find.byType(AppBottomNav),
      matching: find.byType(DecoratedBox),
    ).first,
  );
}

Rect _pillRect(WidgetTester tester) {
  return tester.getRect(find.byKey(const ValueKey("nav-pill")));
}

Rect _badgeRect(WidgetTester tester) {
  return tester.getRect(find.byKey(const ValueKey("nav-badge")));
}

Rect _plusMaterialRect(WidgetTester tester) {
  return tester.getRect(
    find.descendant(
      of: find.byKey(const ValueKey("nav-plus")),
      matching: find.byType(Material),
    ).first,
  );
}

Rect _avatarCircleRect(WidgetTester tester) {
  return tester.getRect(
    find.descendant(
      of: find.byKey(const ValueKey("shell-avatar")),
      matching: find.byType(Container),
    ).first,
  );
}

Rect _avatarHitRect(WidgetTester tester) {
  return tester.getRect(find.byKey(const ValueKey("shell-avatar")));
}

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await loadShotFonts();
  });

  group("r2a shell layout", () {
    for (final caseSpec in [
      (name: "iphone", top: 59.0, bottom: 34.0),
      (name: "web", top: 0.0, bottom: 0.0),
    ]) {
      final isWeb = caseSpec.top == 0;

      testWidgets("appbar avatar nav badge ${caseSpec.name} ±4", (tester) async {
        tester.view.physicalSize = const Size(393, 852);
        tester.view.devicePixelRatio = 1;
        tester.view.padding = FakeViewPadding(
          top: caseSpec.top,
          bottom: caseSpec.bottom,
        );
        tester.view.viewPadding = FakeViewPadding(
          top: caseSpec.top,
          bottom: caseSpec.bottom,
        );
        addTearDown(tester.view.reset);

        var avatarTaps = 0;
        await tester.pumpWidget(
          _shellFrame(
            padTop: caseSpec.top,
            padBottom: caseSpec.bottom,
            badgeCount: 4,
            onAvatar: () => avatarTaps++,
            body: const SizedBox.expand(),
          ),
        );
        await tester.pump();

        // Flutter AppBar Material paints status+toolbar (0..56+padTop).
        // Ticket 2.1 toolbar band is padTop..(padTop+56); content coords below.
        final appBarBottom = isWeb ? 56.0 : 115.0;
        final titleY = isWeb ? 14.0 : 73.0;
        final avatarHitY = isWeb ? 4.0 : 63.0;
        final avatarY = isWeb ? 10.0 : 69.0;
        final navTop = isWeb ? 788.0 : 754.0;
        final pillY = isWeb ? 796.0 : 762.0;
        final plusY = isWeb ? 796.0 : 762.0;
        final badgeY = isWeb ? 792.0 : 758.0;
        final labelY = isWeb ? 828.0 : 794.0;

        final appBar = tester.getRect(find.byType(AppBar));
        expect(appBar.left, closeTo(0, 4));
        expect(appBar.top, closeTo(0, 4));
        expect(appBar.right, closeTo(393, 4));
        expect(appBar.bottom, closeTo(appBarBottom, 4));
        expect(appBar.height, closeTo(56 + caseSpec.top, 4));

        final title = tester.getRect(
          find.descendant(of: find.byType(AppBar), matching: find.text(S.overview)),
        );
        expect(title.left, closeTo(16, 4));
        expect(title.top, closeTo(titleY, 4));
        expect(title.height, closeTo(28, 4));

        final hit = _avatarHitRect(tester);
        expect(hit.left, closeTo(341, 4));
        expect(hit.top, closeTo(avatarHitY, 4));
        expect(hit.width, closeTo(48, 4));
        expect(hit.height, closeTo(48, 4));

        final circle = _avatarCircleRect(tester);
        expect(circle.left, closeTo(347, 4));
        expect(circle.top, closeTo(avatarY, 4));
        expect(circle.width, closeTo(36, 4));
        expect(circle.height, closeTo(36, 4));

        expect(find.bySemanticsLabel(S.personal), findsOneWidget);
        await tester.tap(find.bySemanticsLabel(S.personal));
        await tester.pump();
        expect(avatarTaps, 1);

        final nav = _decoratedNavRect(tester);
        expect(nav.left, closeTo(0, 4));
        expect(nav.top, closeTo(navTop, 4));
        expect(nav.right, closeTo(393, 4));
        expect(nav.bottom, closeTo(852, 4));

        final pill = _pillRect(tester);
        expect(pill.left, closeTo(15.3, 4));
        expect(pill.top, closeTo(pillY, 4));
        expect(pill.width, closeTo(48, 4));
        expect(pill.height, closeTo(28, 4));

        final plus = _plusMaterialRect(tester);
        expect(plus.left, closeTo(172.5, 4));
        expect(plus.top, closeTo(plusY, 4));
        expect(plus.width, closeTo(48, 4));
        expect(plus.height, closeTo(48, 4));

        final badge = _badgeRect(tester);
        expect(badge.left, closeTo(283.1, 4));
        expect(badge.top, closeTo(badgeY, 4));
        expect(badge.height, closeTo(18, 4));
        expect(badge.width, greaterThanOrEqualTo(18 - 4));
        expect(find.text("4"), findsOneWidget);

        final label = tester.getRect(find.text(S.overview).last);
        expect(label.top, closeTo(labelY, 4));
        expect(label.height, closeTo(16, 4));

        // Touch targets ≥44
        expect(hit.width, greaterThanOrEqualTo(44));
        expect(hit.height, greaterThanOrEqualTo(44));
        expect(plus.width, greaterThanOrEqualTo(44));
        expect(plus.height, greaterThanOrEqualTo(44));

        if (shouldCaptureShots) {
          writeShotText(
            "r2a-shell-badge-${caseSpec.name}.measure.json",
            '{"named":{'
            '"appbar":{"y":${appBar.top},"bottom":${appBar.bottom},"h":${appBar.height}},'
            '"title":{"y":${title.top},"h":${title.height}},'
            '"avatar_hit":{"x":${hit.left},"y":${hit.top},"w":${hit.width},"h":${hit.height}},'
            '"avatar":{"x":${circle.left},"y":${circle.top},"w":${circle.width},"h":${circle.height}},'
            '"nav":{"y":${nav.top},"bottom":${nav.bottom}},'
            '"nav_pill0":{"x":${pill.left},"y":${pill.top},"w":${pill.width},"h":${pill.height}},'
            '"nav_plus":{"x":${plus.left},"y":${plus.top},"w":${plus.width},"h":${plus.height}},'
            '"nav_badge":{"x":${badge.left},"y":${badge.top},"w":${badge.width},"h":${badge.height}}'
            "}}",
          );
        }
        await _maybeShot(tester, "r2a-shell-badge-${caseSpec.name}");
      });

      testWidgets("badge 0 hidden / 120 shows 99+ ${caseSpec.name}", (tester) async {
        tester.view.physicalSize = const Size(393, 852);
        tester.view.devicePixelRatio = 1;
        tester.view.padding = FakeViewPadding(
          top: caseSpec.top,
          bottom: caseSpec.bottom,
        );
        tester.view.viewPadding = FakeViewPadding(
          top: caseSpec.top,
          bottom: caseSpec.bottom,
        );
        addTearDown(tester.view.reset);

        await tester.pumpWidget(
          _shellFrame(
            padTop: caseSpec.top,
            padBottom: caseSpec.bottom,
            badgeCount: 0,
            body: const SizedBox.expand(),
          ),
        );
        await tester.pump();
        expect(find.byKey(const ValueKey("nav-badge")), findsNothing);

        await tester.pumpWidget(
          _shellFrame(
            padTop: caseSpec.top,
            padBottom: caseSpec.bottom,
            badgeCount: 120,
            body: const SizedBox.expand(),
          ),
        );
        await tester.pump();
        expect(find.text("99+"), findsOneWidget);
        final badge = _badgeRect(tester);
        expect(badge.width, closeTo(28, 4));
        expect(badge.left, closeTo(273.1, 4));
      });

      testWidgets("toast 1 line ${caseSpec.name} ±4", (tester) async {
        tester.view.physicalSize = const Size(393, 852);
        tester.view.devicePixelRatio = 1;
        tester.view.padding = FakeViewPadding(
          top: caseSpec.top,
          bottom: caseSpec.bottom,
        );
        tester.view.viewPadding = FakeViewPadding(
          top: caseSpec.top,
          bottom: caseSpec.bottom,
        );
        addTearDown(tester.view.reset);

        await tester.pumpWidget(
          _shellFrame(
            padTop: caseSpec.top,
            padBottom: caseSpec.bottom,
            badgeCount: 4,
            body: Builder(
              builder: (context) {
                return Center(
                  child: TextButton(
                    onPressed: () => showAppToast(context, S.toastExpenseAdded),
                    child: const Text("show-toast"),
                  ),
                );
              },
            ),
          ),
        );
        await tester.tap(find.text("show-toast"));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 50));

        final toastTop = isWeb ? 732.0 : 698.0;
        final toastBottom = isWeb ? 780.0 : 746.0;
        final toast = _toastMaterialRect(tester);
        expect(toast.left, closeTo(16, 4));
        expect(toast.right, closeTo(377, 4));
        expect(toast.top, closeTo(toastTop, 4));
        expect(toast.bottom, closeTo(toastBottom, 4));
        expect(toast.height, closeTo(48, 4));

        final snack = tester.widget<SnackBar>(find.byType(SnackBar));
        expect(snack.elevation, 0);
        final colors =
            tester.element(find.byType(SnackBar)).findAncestorWidgetOfExactType<MaterialApp>() !=
                    null
                ? Theme.of(tester.element(find.byType(SnackBar))).extension<AppColorScheme>()!
                : AppTheme.build().extension<AppColorScheme>()!;
        expect(snack.backgroundColor, colors.toastBg);

        if (shouldCaptureShots) {
          writeShotText(
            "r2a-toast-1-${caseSpec.name}.measure.json",
            '{"named":{"toast":{"x":${toast.left},"y":${toast.top},"bottom":${toast.bottom},"h":${toast.height}}}}',
          );
        }
        await _maybeShot(tester, "r2a-toast-1-${caseSpec.name}");
      });

      testWidgets("toast 2 lines invite ${caseSpec.name} ±4", (tester) async {
        tester.view.physicalSize = const Size(393, 852);
        tester.view.devicePixelRatio = 1;
        tester.view.padding = FakeViewPadding(
          top: caseSpec.top,
          bottom: caseSpec.bottom,
        );
        tester.view.viewPadding = FakeViewPadding(
          top: caseSpec.top,
          bottom: caseSpec.bottom,
        );
        addTearDown(tester.view.reset);

        await tester.pumpWidget(
          _shellFrame(
            padTop: caseSpec.top,
            padBottom: caseSpec.bottom,
            badgeCount: 4,
            body: Builder(
              builder: (context) {
                return Center(
                  child: TextButton(
                    onPressed: () => showAppToast(context, S.toastInviteSent),
                    child: const Text("show-toast-2"),
                  ),
                );
              },
            ),
          ),
        );
        await tester.tap(find.text("show-toast-2"));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 50));

        final toastTop = isWeb ? 712.0 : 678.0;
        final toastBottom = isWeb ? 780.0 : 746.0;
        final toast = _toastMaterialRect(tester);
        expect(toast.left, closeTo(16, 4));
        expect(toast.right, closeTo(377, 4));
        expect(toast.top, closeTo(toastTop, 4));
        expect(toast.bottom, closeTo(toastBottom, 4));
        expect(toast.height, closeTo(68, 4));

        final text = tester.widget<Text>(find.text(S.toastInviteSent));
        expect(text.maxLines, 2);
        expect(text.overflow, TextOverflow.ellipsis);

        if (shouldCaptureShots) {
          writeShotText(
            "r2a-toast-2-${caseSpec.name}.measure.json",
            '{"named":{"toast":{"x":${toast.left},"y":${toast.top},"bottom":${toast.bottom},"h":${toast.height}}}}',
          );
        }
        await _maybeShot(tester, "r2a-toast-2-${caseSpec.name}");
      });

      testWidgets("error view standalone ${caseSpec.name} ±4", (tester) async {
        tester.view.physicalSize = const Size(393, 852);
        tester.view.devicePixelRatio = 1;
        tester.view.padding = FakeViewPadding(
          top: caseSpec.top,
          bottom: caseSpec.bottom,
        );
        tester.view.viewPadding = FakeViewPadding(
          top: caseSpec.top,
          bottom: caseSpec.bottom,
        );
        addTearDown(tester.view.reset);

        var retries = 0;
        await tester.pumpWidget(
          _shellFrame(
            padTop: caseSpec.top,
            padBottom: caseSpec.bottom,
            badgeCount: 4,
            body: ListView(
              padding: const EdgeInsets.fromLTRB(0, 8, 0, 24),
              children: [
                ErrorView(
                  message: S.loadFailedTitle,
                  description: S.loadFailedHint,
                  onRetry: () => retries++,
                ),
              ],
            ),
          ),
        );
        await tester.pump();

        // 2.6: ErrorView card inside MobileViewport (x 16–377)
        final card = tester.getRect(
          find.descendant(
            of: find.byType(ErrorView),
            matching: find.byType(Material),
          ).first,
        );
        final cardTop = isWeb ? 64.0 : 123.0;
        final cardBottom = isWeb ? 298.0 : 357.0;
        expect(card.left, closeTo(16, 4));
        expect(card.right, closeTo(377, 4));
        expect(card.top, closeTo(cardTop, 4));
        expect(card.bottom, closeTo(cardBottom, 4));
        expect(card.height, closeTo(234, 4));

        final icon = tester.getRect(
          find.descendant(
            of: find.byType(ErrorView),
            matching: find.byType(Container),
          ).first,
        );
        final iconY = isWeb ? 89.0 : 148.0;
        expect(icon.left, closeTo(168.5, 4));
        expect(icon.top, closeTo(iconY, 4));
        expect(icon.width, closeTo(56, 4));
        expect(icon.height, closeTo(56, 4));

        final retry = tester.getRect(find.widgetWithText(OutlinedButton, S.retry));
        final retryY = isWeb ? 225.0 : 284.0;
        expect(retry.left, closeTo(41, 4));
        expect(retry.right, closeTo(352, 4));
        expect(retry.top, closeTo(retryY, 4));
        expect(retry.height, closeTo(48, 4));
        expect(retry.height, greaterThanOrEqualTo(44));

        final desc = tester.widget<Text>(find.text(S.loadFailedHint));
        expect(desc.style?.fontWeight, FontWeight.w500);

        await tester.tap(find.text(S.retry));
        await tester.pump();
        expect(retries, 1);

        if (shouldCaptureShots) {
          writeShotText(
            "r2a-error-${caseSpec.name}.measure.json",
            '{"named":{'
            '"err_card":{"x":${card.left},"y":${card.top},"bottom":${card.bottom},"h":${card.height}},'
            '"err_icon":{"x":${icon.left},"y":${icon.top},"w":${icon.width},"h":${icon.height}},'
            '"btn_retry":{"x":${retry.left},"y":${retry.top},"h":${retry.height}}'
            "}}",
          );
        }
        await _maybeShot(tester, "r2a-error-${caseSpec.name}");
      });
    }
  });
}
