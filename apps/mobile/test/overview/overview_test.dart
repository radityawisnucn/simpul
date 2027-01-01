import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/core/design/loading.dart';
import 'package:simpul/core/design/tokens.dart';
import 'package:simpul/core/semantics_ids.dart';
import 'package:simpul/features/money_view/money_view.dart';
import 'package:simpul/features/activity/presentation/spending_chart.dart';
import 'package:simpul/features/overview/domain/daily_spending.dart';
import 'package:simpul/features/overview/presentation/overview_screen.dart';
import 'package:simpul/features/overview/presentation/overview_tiles.dart';
import 'package:simpul/features/report/domain/category_report.dart';
import 'package:simpul/features/report/domain/month_report.dart';
import 'package:simpul/features/report/presentation/foreign_note.dart';

import '../record/record_robot.dart';
import '../record/server_fixture.dart';
import '../support/pump_app.dart';

final _month = (DateTime.now().year, DateTime.now().month);

void main() {
  test('the change compares the same days of the month before', () {
    DailySpending of(List<int> days, List<int> before) =>
        DailySpending(currency: 'IDR', days: days, before: before);
    expect(of([100, 50], [100, 0, 900]).changeTenths, 500);
    expect(of([50], [100, 900]).changeTenths, -500);
    // Nothing to compare with is not "up by infinity".
    expect(of([50], [0, 900]).changeTenths, isNull);
    // The 31st against a month of 28 days.
    expect(of(List.filled(31, 1), List.filled(28, 1)).changeTenths, 107);
    expect(cumulative([5, 0, -2, 4]), [5, 5, 3, 7]);
  });

  testWidgets('each tile shows its figure and opens its page', (tester) async {
    final (money, _) = await signedIn(tester);
    money
      ..daily = const DailySpending(
        currency: 'IDR',
        days: [100000, 50000],
        before: [100000, 0, 900000],
      )
      ..categorySpending = const CategoryReport(
        currency: 'IDR',
        items: [
          (code: 'transport', spentMinor: 100000),
          (code: null, spentMinor: 50000),
        ],
      )
      ..reports = {
        _month: const MonthReport(
          currency: 'IDR',
          inflowMinor: 600000,
          outflowMinor: 150000,
        ),
      };
    await tapId(tester, SemanticsIds.homeOverviewButton);

    expect(
      textIn(SemanticsIds.overviewLeftTile, 'Sisa di Budget'),
      findsWidgets,
    );
    expect(
      textIn(SemanticsIds.overviewTrendTile, 'Rp 150.000'),
      findsOneWidget,
    );
    expect(find.textContaining('+50,0% dari '), findsOneWidget);
    expect(
      textIn(SemanticsIds.overviewCategoryTile, 'Transportasi · 66,7%'),
      findsOneWidget,
    );
    expect(textIn(SemanticsIds.overviewFlowTile, 'Rp 450.000'), findsOneWidget);
    expect(find.text('75,0% pemasukan tersisa'), findsOneWidget);
    // No goal and no bill: no empty tile for them.
    expect(byId(SemanticsIds.overviewGoalsTile), findsNothing);
    expect(byId(SemanticsIds.overviewBillsTile), findsNothing);

    await tapId(tester, SemanticsIds.overviewStreakTile);
    expect(byId(SemanticsIds.streakCountText), findsOneWidget);
    await tapId(tester, SemanticsIds.streakCloseButton);
    // Reports open over the page and leave the user on it.
    await tapId(tester, SemanticsIds.overviewFlowTile);
    expect(byId(SemanticsIds.reportBackButton), findsOneWidget);
    await tapId(tester, SemanticsIds.reportBackButton);
    await tapId(tester, SemanticsIds.overviewCategoryTile);
    expect(byId('${SemanticsIds.activitySliceItem}.0'), findsOneWidget);
    await tapId(tester, SemanticsIds.overviewCategoryCloseButton);
    await tapId(tester, SemanticsIds.overviewLeftTile);
    await tapId(tester, SemanticsIds.homeBudgetsCloseButton);
    expect(byId(SemanticsIds.overviewLeftTile), findsOneWidget);
  });

  testWidgets('left in Budgets is one figure, less what is overspent', (
    tester,
  ) async {
    const over = BudgetView(
      id: 'e9',
      name: 'Hiburan',
      remainingMinor: -500000,
      limitMinor: 100000,
    );
    final jago = serverView.wallets.first;
    await signedIn(
      tester,
      view: serverView.copyWith(
        budgets: [...serverView.budgets, over],
        wallets: [
          jago.copyWith(
            balanceMinor: jago.balanceMinor,
            freeFundsMinor: jago.freeFundsMinor,
            pockets: jago.pockets,
            budgets: [...jago.budgets, over],
          ),
          ...serverView.wallets.skip(1),
        ],
      ),
    );
    // 300.000 on each of two Wallets, less 500.000.
    await openPath(tester, '/budgets');
    expect(textIn(SemanticsIds.budgetsTotalText, 'Rp 100.000'), findsOneWidget);
    await openPath(tester, '/overview');
    // The tile draws its words twice, once for each ink.
    expect(textIn(SemanticsIds.overviewLeftTile, 'Rp 100.000'), findsWidgets);
    // Home speaks of one Wallet, and says so.
    await openPath(tester, '/home');
    expect(find.textContaining('Hanya Jago'), findsOneWidget);
  });

  testWidgets('a figure that fails to load says so and can be tried again', (
    tester,
  ) async {
    final (money, container) = await signedIn(tester);
    money
      ..dailyError = StateError('down')
      ..categoryError = StateError('down');
    container
      ..invalidate(dailySpendingProvider)
      ..invalidate(categoryReportProvider);
    await openPath(tester, '/overview');
    expect(byId(SemanticsIds.overviewErrorText), findsOneWidget);
    expect(byId(SemanticsIds.overviewLeftTile), findsOneWidget);

    money
      ..dailyError = null
      ..categoryError = null;
    final gate = money.dailyGate = Completer<void>();
    await tester.ensureVisible(byId(SemanticsIds.overviewRetryButton));
    await tester.tap(byId(SemanticsIds.overviewRetryButton));
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.byType(Loading), findsOneWidget);
    expect(byId(SemanticsIds.overviewErrorText), findsNothing);
    gate.complete();
    await tester.pumpAndSettle();
    expect(byId(SemanticsIds.overviewErrorText), findsNothing);
    expect(byId(SemanticsIds.overviewTrendTile), findsOneWidget);
  });

  testWidgets('spending left out of the month before is said too', (
    tester,
  ) async {
    final (money, container) = await signedIn(tester);
    money.daily = const DailySpending(
      currency: 'IDR',
      days: [1000],
      before: [2000],
      excludedCount: 2,
      foreignExcluded: true,
    );
    container.invalidate(dailySpendingProvider);
    await openPath(tester, '/overview');

    expect(tester.widget<ForeignNote>(find.byType(ForeignNote)).count, 2);
  });

  for (final dark in [false, true]) {
    testWidgets(
      'every tile has the surface of a card, ${dark ? 'dark' : 'light'}',
      (tester) async {
        tester.platformDispatcher.platformBrightnessTestValue = dark
            ? Brightness.dark
            : Brightness.light;
        addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
        final (money, _) = await signedIn(tester);
        money
          ..daily = const DailySpending(
            currency: 'IDR',
            days: [1000],
            before: [2000],
          )
          ..categorySpending = const CategoryReport(
            currency: 'IDR',
            items: [(code: 'transport', spentMinor: 1000)],
          )
          ..reports = {
            _month: const MonthReport(
              currency: 'IDR',
              inflowMinor: 6000,
              outflowMinor: 1000,
            ),
          };
        await openPath(tester, '/overview');

        final tiles = find.byType(OverviewTile);
        expect(tiles, findsAtLeast(4));
        for (var i = 0; i < tiles.evaluate().length; i++) {
          final card = tester.widget<Material>(
            find
                .descendant(of: tiles.at(i), matching: find.byType(Material))
                .first,
          );
          expect(card.color, dark ? WarnaDark.surface : Warna.surface);
        }
      },
    );
  }

  testWidgets('the report is named after the tile that opens it', (
    tester,
  ) async {
    await signedIn(tester);
    await openPath(tester, '/report');
    expect(byId(SemanticsIds.reportNextButton), findsOneWidget);
    expect(find.text('Arus uang'), findsOneWidget);
    expect(find.text('Laporan'), findsNothing);
  });
}
