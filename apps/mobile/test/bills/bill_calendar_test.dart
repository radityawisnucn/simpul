import 'package:flutter/material.dart' show IconButton;
import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/core/semantics_ids.dart';
import 'package:simpul/features/bills/domain/bill.dart';
import 'package:simpul/features/bills/presentation/bills_controller.dart';
import 'package:simpul/features/money_view/money_view.dart';
import 'package:simpul/features/money_view/money_view_provider.dart';
import 'package:simpul/features/setup/presentation/wallet_card.dart';

import '../record/record_robot.dart';
import '../support/fake_auth_repository.dart';
import '../support/fake_bills_repository.dart';
import '../support/pump_app.dart';

Bill _bill(
  String name,
  DateTime due, {
  BillCycle cycle = BillCycle.monthly,
  int? anchor,
  bool active = true,
}) => Bill(
  id: name,
  name: name,
  kind: BillKind.expense,
  amountMinor: 100000,
  cycle: cycle,
  nextDue: due,
  anchorDay: anchor,
  active: active,
  accountId: 'a1',
  budgetId: 'e1',
  monthlyEquivalentMinor: 100000,
);

void main() {
  test('a weekly bill falls due each week from its next date on', () {
    final dues = duesInMonth([
      _bill('Sampah', DateTime(2026, 12, 10), cycle: BillCycle.weekly),
    ], DateTime(2026, 12));
    expect(dues.map((d) => d.on.day), [10, 17, 24, 31]);
  });

  test('a bill on the 31st comes back to it after a short month', () {
    final bill = _bill('Sewa', DateTime(2027, 1, 31), anchor: 31);
    int day(int month) =>
        duesInMonth([bill], DateTime(2027, month)).single.on.day;
    expect([day(1), day(2), day(3)], [31, 28, 31]);
    expect(duesInMonth([bill], DateTime(2026, 12)), isEmpty);
  });

  test('a paused bill is not on the calendar', () {
    expect(
      duesInMonth([
        _bill('Gym', DateTime(2026, 12, 3), active: false),
      ], DateTime(2026, 12)),
      isEmpty,
    );
  });

  Future<void> open(WidgetTester tester, List<Bill> bills) async {
    await pumpApp(
      tester,
      FakeAuthRepository()..restored = fakeSession(),
      bills: FakeBillsRepository(bills: bills),
      overrides: [
        moneyViewProvider.overrideWithValue(sampleMoneyView),
        billsClockProvider.overrideWithValue(() => DateTime(2026, 12, 8)),
      ],
    );
    await openPath(tester, '/bills');
  }

  String day(String date) => '${SemanticsIds.billsDayItem}.$date';
  String row(String id) => '${SemanticsIds.billsItem}.$id';

  testWidgets('a day with one bill opens it, a day without does nothing', (
    tester,
  ) async {
    await open(tester, [_bill('Listrik', DateTime(2026, 12, 9))]);

    await tapId(tester, day('2026-12-10'));
    expect(byId(SemanticsIds.billsPayAction), findsNothing);
    await tapId(tester, day('2026-12-09'));
    expect(byId(SemanticsIds.billsPayAction), findsOneWidget);
    expect(find.text('Tiap tanggal 9'), findsWidgets);
  });

  testWidgets('bills on one day pile up and a tap lists them', (tester) async {
    await open(tester, [
      _bill('Listrik', DateTime(2026, 12, 9)),
      _bill('Internet', DateTime(2026, 12, 9)),
      _bill('Musik', DateTime(2026, 12, 9)),
    ]);
    expect(textIn(day('2026-12-09'), '+2'), findsOneWidget);

    await tapId(tester, day('2026-12-09'));
    expect(textIn(SemanticsIds.billsDayText, 'Rp 300.000'), findsOneWidget);
    await tapId(tester, '${SemanticsIds.billsDayBillItem}.Internet');
    expect(byId(SemanticsIds.billsDayText), findsNothing);
    expect(byId(SemanticsIds.billsPayAction), findsOneWidget);
  });

  testWidgets('the month ahead has its own figure; the past is not offered', (
    tester,
  ) async {
    await open(tester, [
      _bill('Sampah', DateTime(2026, 12, 28), cycle: BillCycle.weekly),
    ]);
    IconButton previous() => tester.widget(
      find.descendant(
        of: byId(SemanticsIds.billsMonthPrevButton),
        matching: find.byType(IconButton),
      ),
    );
    expect(previous().onPressed, isNull);

    await tapId(tester, SemanticsIds.billsMonthNextButton);
    // 4, 11, 18 and 25 January.
    expect(textIn(SemanticsIds.billsUnpaidText, 'Rp 400.000'), findsOneWidget);
    expect(find.text('Tiap Senin'), findsOneWidget);
    expect(find.text('4 × Rp 100.000'), findsOneWidget);
    expect(previous().onPressed, isNotNull);
  });

  testWidgets('the year shows its months, and one of them opens', (
    tester,
  ) async {
    await open(tester, [_bill('Internet', DateTime(2026, 12, 20))]);
    expect(
      textIn('${SemanticsIds.billsPeriodItem}.month', 'Desember'),
      findsOneWidget,
    );
    await tapId(tester, '${SemanticsIds.billsPeriodItem}.year');
    await tapId(tester, SemanticsIds.billsMonthNextButton);
    expect(
      textIn(SemanticsIds.billsUnpaidText, 'Rp 1.200.000'),
      findsOneWidget,
    );

    await tapId(tester, '${SemanticsIds.billsMonthItem}.2027-03');
    expect(
      textIn('${SemanticsIds.billsPeriodItem}.month', 'Maret'),
      findsOneWidget,
    );
    expect(byId(day('2027-03-20')), findsOneWidget);
  });

  testWidgets('the list can be a stack of cards', (tester) async {
    await open(tester, [_bill('Listrik', DateTime(2026, 12, 9))]);
    expect(find.byType(WalletStack), findsNothing);
    await tapId(tester, SemanticsIds.billsViewButton);

    expect(find.byType(WalletStack), findsOneWidget);
    await tapId(tester, row('Listrik'));
    expect(byId(SemanticsIds.billsPayAction), findsOneWidget);
  });

  testWidgets('a bill paid this month stays on the day it was paid', (
    tester,
  ) async {
    await open(tester, [_bill('Listrik', DateTime(2026, 12, 9))]);
    await tapId(tester, row('Listrik'));
    await tapId(tester, SemanticsIds.billsPayAction);
    await tapId(tester, SemanticsIds.billsPaySaveButton);

    expect(byId('${SemanticsIds.billsPaidItem}.Listrik'), findsOneWidget);
    await tapId(tester, day('2026-12-08'));
    expect(byId(SemanticsIds.billsEditAction), findsOneWidget);
  });
}
