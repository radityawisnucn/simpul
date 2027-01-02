import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/core/design/knot_loader.dart';
import 'package:simpul/core/design/range_calendar.dart';
import 'package:simpul/core/design/ring_icon.dart';
import 'package:simpul/core/semantics_ids.dart';
import 'package:simpul_api/simpul_api.dart'
    show JournalList, standardSerializers;
import 'package:simpul/features/money/data/money_repository.dart';
import 'package:simpul/features/home/presentation/home_screen.dart';
import 'package:simpul/features/home/presentation/home_blocks.dart';
import 'package:simpul/core/design/loading.dart';
import 'package:simpul/features/activity/presentation/activity_period.dart';
import 'package:simpul/features/activity/presentation/spending_chart.dart';
import 'package:simpul/features/cards/domain/member_card.dart';
import 'package:simpul/features/home/presentation/home_tiles.dart';
import 'package:simpul/features/home/presentation/home_transactions.dart';
import 'package:simpul/features/activity/presentation/activity_screen.dart';
import 'package:simpul/features/report/domain/category_report.dart';
import 'package:simpul/features/money_view/money_view_provider.dart';
import 'package:simpul/features/wealth/domain/money_kind.dart';

import '../record/record_robot.dart';
import '../record/server_fixture.dart';
import '../support/fake_auth_repository.dart';
import '../support/fake_cards_repository.dart';
import '../support/fake_money_repository.dart';
import '../support/money_fixtures.dart';
import '../support/pump_app.dart';

String _tile(String name) => '${SemanticsIds.homeTile}.$name';
String _box(String name) => '${SemanticsIds.homeTilesItem}.$name';

const _card = MemberCard(
  id: 'c1',
  name: 'Kopi Tetangga',
  number: 'KT-3318',
  format: CodeFormat.qr,
  color: Color(0xFF0A0B12),
);

void main() {
  testWidgets('Budgets and bills are the first tiles; four fit at most', (
    tester,
  ) async {
    await signedIn(tester);
    expect(byId(_tile('budgets')), findsOneWidget);
    expect(byId(_tile('bills')), findsOneWidget);
    expect(byId(_tile('goals')), findsNothing);

    await tapId(tester, SemanticsIds.homeTilesAddButton);
    for (final t in ['goals', 'investments', 'cards']) {
      await tapId(tester, _box(t));
    }
    await tapId(tester, SemanticsIds.homeTilesCloseButton);
    expect(byId(_tile('goals')), findsOneWidget);
    expect(byId(_tile('investments')), findsOneWidget);
    // The fifth box could not be ticked.
    expect(byId(_tile('cards')), findsNothing);

    await tapId(tester, SemanticsIds.homeTilesAddButton);
    await tapId(tester, _box('budgets'));
    await tapId(tester, _box('cards'));
    await tapId(tester, SemanticsIds.homeTilesCloseButton);
    expect(byId(_tile('budgets')), findsNothing);
    expect(byId(_tile('cards')), findsOneWidget);
  });

  testWidgets('a row has an icon and a switch, and keeps its place', (
    tester,
  ) async {
    await signedIn(tester);
    await tapId(tester, SemanticsIds.homeTilesAddButton);
    double y(String t) => tester.getTopLeft(byId(_box(t))).dy;
    bool on(String t) => tester
        .widget<Switch>(
          find.descendant(of: byId(_box(t)), matching: find.byType(Switch)),
        )
        .value;
    const all = ['budgets', 'bills', 'goals', 'investments', 'cards'];
    final before = [for (final t in all) y(t)];
    expect([for (final t in all) on(t)], [true, true, false, false, false]);
    for (final t in all) {
      expect(
        find.descendant(of: byId(_box(t)), matching: find.byType(RingIcon)),
        findsOneWidget,
      );
      expect(byId('${SemanticsIds.homeTilesHandle}.$t'), findsOneWidget);
    }

    await tapId(tester, _box('budgets'));
    await tapId(tester, _box('goals'));
    expect([for (final t in all) y(t)], before);
    expect([for (final t in all) on(t)], [false, true, true, false, false]);
  });

  ActivityRecord spent(String note, int daysAgo) {
    final now = DateTime.now();
    return ActivityRecord(
      kind: ActivityKind.expense,
      from: (
        account: 'Jago · Utama',
        budget: 'Makan',
        budgeted: true,
        place: (walletId: 'a1', pocket: null, budget: 'e1'),
      ),
      amountMinor: 25000,
      currency: 'IDR',
      occurredAt: DateTime(now.year, now.month, now.day - daysAgo),
      note: note,
      journalId: note,
    );
  }

  testWidgets('Home starts with two weeks, each day under its name', (
    tester,
  ) async {
    tallScreen(tester);
    await signedIn(
      tester,
      activity: [
        spent('Buku', 14),
        spent('Bensin', 13),
        spent('Bakso', 1),
        spent('Kopi', 0),
      ],
    );
    for (final text in ['Hari ini', 'Kemarin', 'Kopi', 'Bakso', 'Bensin']) {
      expect(find.text(text), findsOneWidget, reason: text);
    }
    expect(find.text('Buku'), findsNothing);
  });

  testWidgets('Home loads on while scrolling, then points to Activity', (
    tester,
  ) async {
    final (money, _) = await signedIn(tester, activity: [spent('Kopi', 0)]);
    HistoryPage page(int p) => (
      items: standardSerializers
          .deserializeWith(
            JournalList.serializer,
            journalListJson([
              for (var i = 0; i < 25; i++)
                journalItemJson(
                  'n${p * 25 + i}',
                  'EXPENSE',
                  [postingJson('a1', 'e1', -1000)],
                  at: DateTime.now().toUtc().toIso8601String(),
                  note: 'n${p * 25 + i}',
                ),
            ]),
          )!
          .items
          .toList(),
      nextCursor: 'c${p + 1}',
    );
    money
      ..history = {for (var p = 0; p < 6; p++) p == 0 ? '' : 'c$p': page(p)}
      ..view = money.view.copyWith(freeFundsMinor: 1);
    ProviderScope.containerOf(
      tester.element(find.byType(HomeScreen)),
    ).invalidate(serverMoneyProvider);
    await tester.pumpAndSettle();
    int rows() => tester
        .widgetList<TransactionCard>(find.byType(TransactionCard))
        .fold(0, (n, c) => n + c.transactions.length);
    expect(rows(), 25);
    expect(money.historyAsked.where((a) => a.$2 != null), isEmpty);

    final scroll = tester
        .state<ScrollableState>(
          find
              .ancestor(
                of: find.byType(HomeTransactions),
                matching: find.byType(Scrollable),
              )
              .first,
        )
        .position;
    money.pageGates['c1'] = Completer<void>();
    scroll.jumpTo(scroll.maxScrollExtent);
    await tester.pump();
    await tester.pump();
    // A knot first, then the shape of the rows.
    final bar = find.descendant(
      of: find.byType(NextPage),
      matching: find.byType(KnotLoader),
    );
    expect(bar, findsOneWidget);
    expect(find.byType(SkeletonRows), findsNothing);
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byType(SkeletonRows), findsOneWidget);
    // A reload meanwhile drops the page that was asked for: it is asked again.
    final late = money.pageGates.remove('c1')!;
    money.view = money.view.copyWith(freeFundsMinor: 2);
    ProviderScope.containerOf(
      tester.element(find.byType(HomeScreen)),
    ).invalidate(serverMoneyProvider);
    await tester.pumpAndSettle();
    late.complete();
    await tester.pumpAndSettle();
    expect(rows(), 50);

    for (var i = 0; i < 4; i++) {
      scroll.jumpTo(scroll.maxScrollExtent);
      await tester.pumpAndSettle();
    }
    expect(rows(), homeMostRows);
    expect(money.historyAsked.map((a) => a.$2).nonNulls, ['c1', 'c1', 'c2']);
    await tapId(tester, SemanticsIds.homeMoreTransactionsButton);
    expect(find.byType(ActivityScreen), findsOneWidget);
  });

  testWidgets('the days picked on Home are the days Activity opens on', (
    tester,
  ) async {
    final now = DateTime.now();
    final (money, container) = await signedIn(
      tester,
      view: serverView.copyWith(
        periodStart: DateTime(now.year, now.month),
        periodEnd: DateTime(now.year, now.month + 1, 0),
      ),
    );
    expect(
      container.read(activityPeriodProvider).$1,
      ActivityPeriod.all,
      reason: 'nothing picked yet',
    );
    await tapId(tester, SemanticsIds.homePeriodButton);
    await tapId(tester, '${SemanticsIds.homePeriodPresetItem}.lastMonth');
    await tapId(tester, SemanticsIds.navActivityTab);
    expect(money.spanAsked.last, (
      DateTime(now.year, now.month - 1),
      DateTime(now.year, now.month, 0),
    ));

    await tapId(tester, SemanticsIds.navHomeTab);
    await tapId(tester, SemanticsIds.homePeriodButton);
    await tapId(tester, '${SemanticsIds.homePeriodPresetItem}.week');
    await tapId(tester, SemanticsIds.navActivityTab);
    expect(
      textIn(SemanticsIds.activityPeriodButton, '7 hari terakhir'),
      findsOneWidget,
    );
  });

  testWidgets('the calendar of Home ends three months back and keeps its '
      'height', (tester) async {
    final now = DateTime.now();
    await signedIn(
      tester,
      view: serverView.copyWith(
        periodStart: DateTime(now.year, now.month),
        periodEnd: DateTime(now.year, now.month + 1, 0),
      ),
    );
    await tapId(tester, SemanticsIds.homePeriodButton);
    await tapId(tester, '${SemanticsIds.homePeriodPresetItem}.custom');
    final height = tester.getSize(find.byType(RangeCalendar)).height;
    final back = '${SemanticsIds.homePeriodDay}.prev';
    for (var i = 0; i < 3; i++) {
      expect(canPress(tester, back), isTrue);
      await tapId(tester, back);
      expect(tester.getSize(find.byType(RangeCalendar)).height, height);
    }
    expect(canPress(tester, back), isFalse);
  });

  testWidgets('a tile comes and goes in small steps, in sight of its sheet', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(440, 956);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await signedIn(tester);
    final page = tester.getTopLeft(find.byType(HomeTiles)).dy;
    await tester.tap(byId(SemanticsIds.homeTilesAddButton));
    await tester.pumpAndSettle();
    expect(
      tester.getBottomLeft(find.byType(HomeTiles)).dy,
      lessThan(tester.getTopLeft(byId(SemanticsIds.homeTilesCloseButton)).dy),
    );

    Future<List<double>> steps(String box, Finder tile) async {
      await tester.tap(byId(_box(box)));
      final seen = <double>[];
      for (var i = 0; i < 60; i++) {
        await tester.pump(const Duration(milliseconds: 16));
        if (tile.evaluate().isNotEmpty) seen.add(tester.getTopLeft(tile).dx);
      }
      await tester.pumpAndSettle();
      return seen;
    }

    final bills = find.byKey(const ValueKey(HomeTile.bills)).first;
    final from = tester.getTopLeft(bills).dx;
    final off = await steps('budgets', bills);
    expect(off.last, lessThan(from));
    expect(off.toSet().length, greaterThan(5), reason: 'no jump');
    expect(byId(_tile('budgets')), findsNothing);

    final on = await steps('budgets', bills);
    expect(on.toSet().length, greaterThan(5), reason: 'no jump');
    expect(byId(_tile('budgets')), findsOneWidget);

    // A third is past the edge: the row moves to it.
    await steps('goals', bills);
    expect(tester.getTopRight(byId(_tile('goals'))).dx, lessThanOrEqualTo(440));
    await tapId(tester, SemanticsIds.homeTilesCloseButton);
    expect(tester.getTopLeft(find.byType(HomeTiles)).dy, page);
  });

  testWidgets('taking the last tile off does not change the height', (
    tester,
  ) async {
    await signedIn(tester);
    final height = tester.getSize(find.byType(HomeTiles)).height;
    await tapId(tester, SemanticsIds.homeTilesAddButton);
    await tapId(tester, _box('budgets'));
    await tapId(tester, _box('bills'));
    await tapId(tester, SemanticsIds.homeTilesCloseButton);
    expect(tester.getSize(find.byType(HomeTiles)).height, height);
  });

  test('the filter names what is left out', () {
    const held = {MoneyKind.bank, MoneyKind.stock, MoneyKind.debt};
    expect(KindPreset.of(const {}, held), KindPreset.all);
    for (final p in [KindPreset.cash, KindPreset.investments]) {
      expect(KindPreset.of(p.hidden, held), p);
      expect(p.hidden, contains(MoneyKind.debt));
    }
    expect(KindPreset.of({MoneyKind.debt}, held), KindPreset.custom);
    // Left out but not held: nothing is missing.
    expect(KindPreset.of({MoneyKind.gold}, held), KindPreset.all);
  });

  testWidgets('tiles keep the order they are dragged into', (tester) async {
    await signedIn(tester);
    double x(String t) => tester.getTopLeft(byId(_tile(t))).dx;
    expect(x('budgets'), lessThan(x('bills')));
    await tapId(tester, SemanticsIds.homeTilesAddButton);
    final handle = byId('${SemanticsIds.homeTilesHandle}.bills');
    final drag = await tester.startGesture(tester.getCenter(handle));
    await tester.pump(const Duration(milliseconds: 200));
    for (var i = 0; i < 6; i++) {
      await drag.moveBy(const Offset(0, -15));
      await tester.pump(const Duration(milliseconds: 50));
    }
    await drag.up();
    await tester.pumpAndSettle();
    await tapId(tester, SemanticsIds.homeTilesCloseButton);
    expect(x('bills'), lessThan(x('budgets')));
  });

  testWidgets('member cards have their own view, apart from the money', (
    tester,
  ) async {
    await pumpApp(
      tester,
      FakeAuthRepository()..restored = fakeSession(),
      money: FakeMoneyRepository(serverView),
      cards: FakeCardsRepository([_card]),
    );
    await tapId(tester, SemanticsIds.navWalletTab);
    const card = '${SemanticsIds.walletMemberItem}.c1';
    expect(byId(card), findsNothing);
    await tapId(tester, SemanticsIds.walletKindsButton);
    await tapId(tester, '${SemanticsIds.walletKindsButton}.other');
    expect(byId(card), findsOneWidget);
    expect(byId(SemanticsIds.walletTotalText), findsNothing);
    expect(byId(SemanticsIds.walletAddButton), findsNothing);

    await tapId(tester, card);
    expect(reachable(SemanticsIds.walletMemberAddButton), findsNothing);
    await tapId(tester, card);
    expect(byId(SemanticsIds.cardDetailBarcodeImage), findsOneWidget);
    await tapId(tester, SemanticsIds.cardDetailDoneButton);

    // Back to the money.
    await tapId(tester, SemanticsIds.walletKindsButton);
    await tapId(tester, '${SemanticsIds.walletKindsButton}.all');
    expect(byId(card), findsNothing);
    expect(byId(SemanticsIds.walletTotalText), findsOneWidget);
  });

  testWidgets('member cards are one stack, or grouped by category on request', (
    tester,
  ) async {
    MemberCard card(String id, CardCategory category) => MemberCard(
      id: id,
      name: id,
      number: '123$id',
      format: CodeFormat.qr,
      color: const Color(0xFF0A0B12),
      category: category,
    );
    await pumpApp(
      tester,
      FakeAuthRepository()..restored = fakeSession(),
      money: FakeMoneyRepository(serverView),
      cards: FakeCardsRepository([
        card('gym', CardCategory.sport),
        card('toko', CardCategory.shopping),
        card('buku', CardCategory.shopping),
      ]),
    );
    await tapId(tester, SemanticsIds.navWalletTab);
    await tapId(tester, SemanticsIds.walletKindsButton);
    await tapId(tester, '${SemanticsIds.walletKindsButton}.other');
    double y(String id) =>
        tester.getTopLeft(byId('${SemanticsIds.walletMemberItem}.$id')).dy;
    expect(find.text('Belanja'), findsNothing);
    expect(y('gym'), lessThan(y('toko')));

    await tapId(tester, SemanticsIds.walletMemberGroupButton);
    await tapId(tester, '${SemanticsIds.walletMemberGroupItem}.category');
    expect(find.text('Belanja'), findsOneWidget);
    expect(find.text('Olahraga & kesehatan'), findsOneWidget);
    expect(find.text('Hiburan'), findsNothing, reason: 'no card for it');
    // Shopping comes before sport.
    expect(y('buku'), lessThan(y('gym')));

    // Open, a card is alone: no names of groups, no menu.
    await tapId(tester, '${SemanticsIds.walletMemberItem}.gym');
    expect(reachable('${SemanticsIds.walletMemberItem}.buku'), findsNothing);
    expect(reachable(SemanticsIds.walletMemberGroupButton), findsNothing);
    expect(
      find.semantics.byPredicate((node) => node.label == 'Belanja'),
      findsNothing,
    );
    await tapId(tester, SemanticsIds.cardDetailDoneButton);

    await tapId(tester, SemanticsIds.walletMemberGroupButton);
    await tapId(tester, '${SemanticsIds.walletMemberGroupItem}.stack');
    expect(find.text('Belanja'), findsNothing);
  });

  testWidgets('the chart follows the Wallet and the type', (tester) async {
    final (money, _) = await signedIn(tester);
    money
      ..accountSpending = {
        'a1': const CategoryReport(
          currency: 'IDR',
          items: [(code: 'food_drinks', spentMinor: 123000)],
        ),
      }
      ..categoryIncome = const CategoryReport(
        currency: 'IDR',
        items: [(code: null, spentMinor: 900000)],
      );
    await tapId(tester, SemanticsIds.navActivityTab);
    await tapId(tester, SemanticsIds.activityAccountButton);
    await tapId(tester, '${SemanticsIds.activityAccountItem}.a1');
    expect(find.text('Rp 123.000'), findsWidgets);
    expect(money.accountFlowAsked, contains('a1'));

    await tapId(tester, SemanticsIds.activityFilterButton);
    await tapId(tester, '${SemanticsIds.activityKindItem}.income');
    expect(find.textContaining('Pemasukan '), findsWidgets);
    expect(find.text('Rp 900.000'), findsWidgets);
    // The list is asked of the server too, not picked from one page.
    expect(money.filtersAsked.last, ('INCOME', null));
    await tapId(tester, '${SemanticsIds.activitySliceItem}.0');
    expect(money.earnedOnAsked, ['none']);
    await tapId(tester, SemanticsIds.categoryCloseButton);

    await tapId(tester, SemanticsIds.activityFilterButton);
    await tapId(tester, '${SemanticsIds.activityKindItem}.transfer');
    expect(find.text('Belum ada transfer di periode ini.'), findsOneWidget);
  });

  testWidgets('a period narrows the chart and the list alike', (tester) async {
    final (money, _) = await signedIn(tester);
    await tapId(tester, SemanticsIds.navActivityTab);
    final now = DateTime.now();
    final month = (
      DateTime(now.year, now.month),
      DateTime(now.year, now.month + 1, 0),
    );
    expect(money.categoriesAsked.last, month);

    await tapId(tester, SemanticsIds.activityPeriodButton);
    await tapId(tester, '${SemanticsIds.activityPeriodItem}.week');
    final week = (
      DateTime(now.year, now.month, now.day - 6),
      DateTime(now.year, now.month, now.day),
    );
    expect(money.categoriesAsked.last, week);
    expect(money.flowAsked.last, week);
    expect(money.spanAsked.last, week);
    expect(find.text('Pengeluaran 7 hari terakhir'), findsOneWidget);

    await tapId(tester, SemanticsIds.activityPeriodButton);
    await tapId(tester, '${SemanticsIds.activityPeriodItem}.all');
    expect(money.categoriesAsked.last, month);
  });

  testWidgets('what came in and went out picks what the chart is about', (
    tester,
  ) async {
    final (money, _) = await signedIn(tester);
    await tapId(tester, SemanticsIds.navActivityTab);
    await tapId(tester, '${SemanticsIds.activityFlowItem}.income');
    expect(money.filtersAsked.last, ('INCOME', null));
    // A second tap is everything again.
    await tapId(tester, '${SemanticsIds.activityFlowItem}.income');
    expect(find.text('Semua jenis'), findsOneWidget);
  });

  testWidgets('a search takes the chart\'s place and asks once typing stops', (
    tester,
  ) async {
    final (money, _) = await signedIn(tester);
    await tapId(tester, SemanticsIds.navActivityTab);
    await tapId(tester, SemanticsIds.activityChartButton);
    expect(find.byType(SpendingChart), findsNothing);
    final asked = money.filtersAsked.length;
    for (final text in ['k', 'ko', 'kopi']) {
      await tester.enterText(
        find.descendant(
          of: byId(SemanticsIds.activitySearchInput),
          matching: find.byType(TextField),
        ),
        text,
      );
      await tester.pump(const Duration(milliseconds: 100));
    }
    await tester.pumpAndSettle(const Duration(milliseconds: 400));
    expect(money.filtersAsked.skip(asked), [(null, 'kopi')]);
    expect(find.text('Tidak ada yang cocok'), findsOne);

    await tapId(tester, SemanticsIds.activityChartButton);
    expect(find.byType(SpendingChart), findsOneWidget);
  });

  testWidgets('a search sends the categories whose name it is part of', (
    tester,
  ) async {
    final (money, _) = await signedIn(
      tester,
      catalog: const [
        (id: 'c1', code: 'transport', income: false),
        (id: 'c2', code: 'food_drinks', income: false),
        (id: 'c3', code: 'salary', income: true),
      ],
    );
    await tapId(tester, SemanticsIds.navActivityTab);
    await tapId(tester, SemanticsIds.activityChartButton);
    Future<void> search(String text) async {
      await enter(tester, SemanticsIds.activitySearchInput, text);
      await tester.pumpAndSettle(const Duration(milliseconds: 400));
    }

    // "Makan & minum" and nothing else.
    await search('MINUM');
    expect(money.searchCategoriesAsked, ['food_drinks']);
    // No category is called that: only the text goes.
    await search('jago');
    expect(money.searchCategoriesAsked, ['food_drinks']);
    expect(money.filtersAsked.last, (null, 'jago'));
  });

  testWidgets('large text on a small phone does not overflow', (tester) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 1.6;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    await signedIn(tester);
    expect(tester.takeException(), isNull);
    await tapId(tester, SemanticsIds.navWalletTab);
    expect(tester.takeException(), isNull);
    await tapId(tester, SemanticsIds.walletKindsButton);
    await tapId(tester, '${SemanticsIds.walletKindsButton}.other');
    expect(tester.takeException(), isNull);
    await tapId(tester, SemanticsIds.navActivityTab);
    await tapId(tester, SemanticsIds.activityAccountButton);
    expect(tester.takeException(), isNull);
  });
}
