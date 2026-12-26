import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/core/semantics_ids.dart';
import 'package:simpul/features/cards/domain/member_card.dart';
import 'package:simpul/features/report/domain/category_report.dart';
import 'package:simpul/features/money_view/money_view_provider.dart';
import 'package:simpul/features/wealth/domain/money_kind.dart';

import '../record/record_robot.dart';
import '../record/server_fixture.dart';
import '../support/fake_auth_repository.dart';
import '../support/fake_cards_repository.dart';
import '../support/fake_money_repository.dart';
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

  testWidgets('the transactions follow the days picked', (tester) async {
    final now = DateTime.now();
    final (money, _) = await signedIn(
      tester,
      view: serverView.copyWith(
        periodStart: DateTime(now.year, now.month),
        periodEnd: DateTime(now.year, now.month + 1, 0),
      ),
      activity: [
        ActivityRecord(
          kind: ActivityKind.expense,
          from: (
            account: 'Jago · Utama',
            budget: 'Makan',
            budgeted: true,
            place: (walletId: 'a1', pocket: null, budget: 'e1'),
          ),
          amountMinor: 25000,
          currency: 'IDR',
          occurredAt: now,
          note: 'Kopi',
          journalId: 'j1',
        ),
      ],
    );
    expect(find.text('Kopi'), findsOneWidget);
    expect(money.spanAsked, isEmpty, reason: 'the newest are already here');

    await tapId(tester, SemanticsIds.homePeriodButton);
    await tapId(tester, '${SemanticsIds.homePeriodPresetItem}.lastMonth');
    await tapId(tester, SemanticsIds.homePeriodApplyButton);
    expect(money.spanAsked.last, (
      DateTime(now.year, now.month - 1),
      DateTime(now.year, now.month, 0),
    ));
    expect(find.text('Kopi'), findsNothing);
    expect(byId(SemanticsIds.homeNoTransactionsText), findsOneWidget);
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

  testWidgets('member cards are a group on Wallet and open as a sheet', (
    tester,
  ) async {
    await pumpApp(
      tester,
      FakeAuthRepository()..restored = fakeSession(),
      money: FakeMoneyRepository(serverView),
      cards: FakeCardsRepository([_card]),
    );
    await tapId(tester, SemanticsIds.navWalletTab);
    expect(
      textIn(SemanticsIds.walletMemberGroupButton, '1 kartu'),
      findsOneWidget,
    );
    await tapId(tester, SemanticsIds.walletMemberGroupButton);
    await tapId(tester, '${SemanticsIds.walletMemberItem}.c1');
    expect(
      find.descendant(
        of: find.byType(BottomSheet),
        matching: byId(SemanticsIds.cardDetailBarcodeImage),
      ),
      findsOneWidget,
    );
    await tapId(tester, SemanticsIds.cardDetailDoneButton);
    expect(byId(SemanticsIds.walletMemberGroupButton), findsOneWidget);
  });

  testWidgets('every account has its chart: by arrow, by swipe, by the list', (
    tester,
  ) async {
    final (money, _) = await signedIn(tester);
    money.accountSpending = {
      'a1': const CategoryReport(
        currency: 'IDR',
        items: [(code: 'food_drinks', spentMinor: 123000)],
      ),
      'w2': const CategoryReport(
        currency: 'IDR',
        items: [(code: 'food_drinks', spentMinor: 456000)],
      ),
    };
    await tapId(tester, SemanticsIds.navActivityTab);
    await tapId(tester, SemanticsIds.activityNextButton);
    expect(find.text('Rp 123.000'), findsWidgets);
    expect(money.accountFlowAsked, contains('a1'));
    expect(
      textIn(SemanticsIds.activityAccountButton, 'Jago · Utama'),
      findsOneWidget,
    );

    await tester.ensureVisible(byId('${SemanticsIds.activitySliceItem}.0'));
    await tester.pumpAndSettle();
    await tester.fling(
      byId('${SemanticsIds.activitySliceItem}.0'),
      const Offset(-200, 0),
      800,
    );
    await tester.pumpAndSettle();
    expect(find.text('Rp 456.000'), findsWidgets);

    await tapId(tester, SemanticsIds.activityAccountButton);
    await tapId(tester, '${SemanticsIds.activityAccountItem}.all');
    expect(find.text('Rp 456.000'), findsNothing);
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
    await tapId(tester, SemanticsIds.walletMemberGroupButton);
    expect(tester.takeException(), isNull);
    await tapId(tester, SemanticsIds.navActivityTab);
    await tapId(tester, SemanticsIds.activityAccountButton);
    expect(tester.takeException(), isNull);
  });
}
