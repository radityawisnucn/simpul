import 'package:flutter/material.dart' show IconButton, Icons, Size;
import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/core/semantics_ids.dart';
import 'package:simpul/features/bills/domain/bill.dart';
import 'package:simpul/features/bills/presentation/bills_controller.dart';
import 'package:simpul/features/bills/presentation/bills_screen.dart';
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
  int amount = 100000,
}) => Bill(
  id: name,
  name: name,
  kind: BillKind.expense,
  amountMinor: amount,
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
        billCalendarViewProvider.overrideWith(_Calendar.new),
        billCardsViewProvider.overrideWith(_Rows.new),
        billsClockProvider.overrideWithValue(() => DateTime(2026, 12, 8)),
      ],
    );
    await openPath(tester, '/bills');
  }

  String day(String date) => '${SemanticsIds.billsDayItem}.$date';
  String row(String id) => '${SemanticsIds.billsItem}.$id';

  final december = [
    _bill('Kos', DateTime(2026, 12, 1)),
    _bill('Internet', DateTime(2026, 12, 5)),
    _bill('Listrik', DateTime(2026, 12, 9)),
  ];

  /// What the list shows, by the id of the bill.
  List<String> listed() => [
    for (final b in december)
      if (byId(row(b.id)).evaluate().isNotEmpty) b.id,
  ];

  Future<void> drag(WidgetTester tester, String from, String to) async {
    await tester.timedDragFrom(
      tester.getCenter(byId(day(from))),
      tester.getCenter(byId(day(to))) - tester.getCenter(byId(day(from))),
      const Duration(milliseconds: 300),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('a tap on a day filters the list and opens nothing', (
    tester,
  ) async {
    await open(tester, december);
    await tapId(tester, day('2026-12-01'));
    expect(listed(), ['Kos']);
    expect(byId(SemanticsIds.billsPayAction), findsNothing);
    expect(isSelected(tester, day('2026-12-01')), isTrue);
    expect(isSelected(tester, day('2026-12-05')), isFalse);

    await tapId(tester, day('2026-12-05'));
    expect(listed(), ['Internet']);
    await tapId(tester, row('Internet'));
    expect(byId(SemanticsIds.billsPayAction), findsOneWidget);
  });

  testWidgets('the same day again, or the cross, shows all', (tester) async {
    await open(tester, december);
    await tapId(tester, day('2026-12-01'));
    await tapId(tester, day('2026-12-01'));
    expect(listed(), ['Kos', 'Internet', 'Listrik']);

    await tapId(tester, day('2026-12-01'));
    await tapId(tester, SemanticsIds.billsDayClearButton);
    expect(listed(), ['Kos', 'Internet', 'Listrik']);
    expect(byId(SemanticsIds.billsDayClearButton), findsNothing);
  });

  testWidgets('a day without a bill says so', (tester) async {
    await open(tester, december);
    await tapId(tester, day('2026-12-10'));
    expect(listed(), isEmpty);
    expect(byId(SemanticsIds.billsDayEmptyText), findsOneWidget);
  });

  testWidgets('a drag over days picks all of them, in either direction', (
    tester,
  ) async {
    await open(tester, december);
    await drag(tester, '2026-12-01', '2026-12-05');
    expect(listed(), ['Kos', 'Internet']);
    expect(isSelected(tester, day('2026-12-03')), isTrue);
    expect(textIn(SemanticsIds.billsDayText, 'Rp 200.000'), findsOneWidget);
    // The cross ends where the rows do.
    expect(
      tester.getRect(byId(SemanticsIds.billsDayClearButton)).right,
      tester.getRect(byId(row('Kos'))).right,
    );

    await drag(tester, '2026-12-11', '2026-12-08');
    expect(listed(), ['Listrik']);
    for (final (date, inside) in [
      ('2026-12-07', false),
      ('2026-12-08', true),
      ('2026-12-11', true),
      ('2026-12-12', false),
    ]) {
      expect(isSelected(tester, day(date)), inside, reason: date);
    }
  });

  testWidgets('holding a day and sliding down picks across weeks', (
    tester,
  ) async {
    await open(tester, december);
    final hand = await tester.startGesture(
      tester.getCenter(byId(day('2026-12-05'))),
    );
    await tester.pump(const Duration(milliseconds: 400));
    await hand.moveTo(tester.getCenter(byId(day('2026-12-09'))));
    await hand.up();
    await tester.pumpAndSettle();
    expect(listed(), ['Internet', 'Listrik']);
  });

  testWidgets('a drag down scrolls the page and picks nothing', (tester) async {
    await open(tester, december);
    final before = tester.getTopLeft(byId(day('2026-12-09'))).dy;
    await tester.timedDrag(
      byId(day('2026-12-09')),
      const Offset(0, -120),
      const Duration(milliseconds: 100),
    );
    await tester.pumpAndSettle();
    expect(tester.getTopLeft(byId(day('2026-12-09'))).dy, lessThan(before));
    expect(byId(SemanticsIds.billsDayClearButton), findsNothing);
  });

  testWidgets('a screen reader ends the span with a second day', (
    tester,
  ) async {
    await open(tester, december);
    Future<void> act(String date) async {
      tester.semantics.tap(
        find.semantics.byPredicate((n) => n.identifier == day(date)),
      );
      await tester.pumpAndSettle();
    }

    await act('2026-12-01');
    expect(listed(), ['Kos']);
    await act('2026-12-05');
    expect(listed(), ['Kos', 'Internet']);
    await act('2026-12-09');
    expect(listed(), ['Listrik']);
    await act('2026-12-09');
    expect(listed(), ['Kos', 'Internet', 'Listrik']);
  });

  testWidgets('another month drops the choice', (tester) async {
    await open(tester, december);
    await tapId(tester, day('2026-12-05'));
    await tapId(tester, SemanticsIds.billsMonthNextButton);
    expect(byId(SemanticsIds.billsDayClearButton), findsNothing);
    expect(listed(), ['Kos', 'Internet', 'Listrik']);
    // Gone, not only out of sight.
    await tapId(tester, SemanticsIds.billsMonthPrevButton);
    expect(byId(SemanticsIds.billsDayClearButton), findsNothing);
  });

  testWidgets('holding an empty cell picks nothing', (tester) async {
    await open(tester, december);
    // December 2026 starts on a Tuesday: the cell before it is empty.
    final first = tester.getRect(byId(day('2026-12-01')));
    final hand = await tester.startGesture(
      first.centerLeft - Offset(first.width / 2 + 4, 0),
    );
    await tester.pump(const Duration(milliseconds: 400));
    await hand.moveBy(const Offset(0, 4));
    await hand.up();
    await tester.pumpAndSettle();
    expect(byId(SemanticsIds.billsDayClearButton), findsNothing);
  });

  testWidgets('filtering does not shorten the page', (tester) async {
    await open(tester, december);
    await tester.drag(byId(row('Listrik')), const Offset(0, -2000));
    await tester.pumpAndSettle();
    final before = tester.getTopLeft(byId(day('2026-12-30'))).dy;
    await tester.tap(byId(day('2026-12-30')));
    await tester.pumpAndSettle();
    expect(isSelected(tester, day('2026-12-30')), isTrue);
    expect(tester.getTopLeft(byId(day('2026-12-30'))).dy, before);
  });

  testWidgets('the picked days and their sum fit in large text', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    await open(tester, december);
    await tester.ensureVisible(byId(day('2026-12-01')));
    await tester.pumpAndSettle();
    await drag(tester, '2026-12-01', '2026-12-05');
    expect(find.text('1 - 5 Desember'), findsOneWidget);
    expect(byId(SemanticsIds.billsDayText), findsOneWidget);
    expect(tester.takeException(), isNull);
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
    for (final id in ['Listrik', 'Internet', 'Musik']) {
      expect(byId(row(id)), findsOneWidget);
    }
  });

  testWidgets('a weekly bill in a span is one row that counts its times', (
    tester,
  ) async {
    await open(tester, [
      _bill('Sampah', DateTime(2026, 12, 14), cycle: BillCycle.weekly),
    ]);
    final hand = await tester.startGesture(
      tester.getCenter(byId(day('2026-12-14'))),
    );
    await tester.pump(const Duration(milliseconds: 400));
    await hand.moveTo(tester.getCenter(byId(day('2026-12-21'))));
    await hand.up();
    await tester.pumpAndSettle();
    expect(find.text('2 × Rp 100.000'), findsOneWidget);
    expect(textIn(SemanticsIds.billsDayText, 'Rp 200.000'), findsOneWidget);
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
    expect(byId(SemanticsIds.billsCardPayButton), findsOneWidget);
  });

  testWidgets('another pick swaps the cards at once', (tester) async {
    await open(tester, [
      _bill('Kos', DateTime(2026, 12, 1)),
      _bill('Internet', DateTime(2026, 12, 5), amount: 395000),
    ]);
    await tapId(tester, SemanticsIds.billsViewButton);
    await tapId(tester, day('2026-12-01'));
    await tester.ensureVisible(byId(day('2026-12-05')));
    await tester.pumpAndSettle();
    await tester.tap(byId(day('2026-12-05')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 60));
    expect(
      find.descendant(
        of: find.byType(WalletStack),
        matching: find.text('Rp 100.000'),
      ),
      findsNothing,
    );
    expect(
      find.descendant(
        of: find.byType(WalletStack),
        matching: find.text('Rp 395.000'),
      ),
      findsWidgets,
    );
  });

  testWidgets('a bill paid this month stays on the day it was paid', (
    tester,
  ) async {
    await open(tester, [_bill('Listrik', DateTime(2026, 12, 9))]);
    await tapId(tester, row('Listrik'));
    await tapId(tester, SemanticsIds.billsPayAction);
    await tapId(tester, SemanticsIds.billsPaySaveButton);

    expect(byId('${SemanticsIds.billsPaidItem}.Listrik'), findsOneWidget);
    // In words, never as a tick that somebody might have set.
    expect(find.text('Dibayar 8 Des'), findsOneWidget);
    expect(find.byIcon(Icons.check), findsNothing);
    await tapId(tester, day('2026-12-08'));
    expect(byId('${SemanticsIds.billsPaidItem}.Listrik'), findsOneWidget);
    expect(
      tester.getSemantics(byId(day('2026-12-08'))).label,
      '8 Desember, 1 tagihan: Listrik (dibayar)',
    );
  });
}

/// The calendar is open and the bills are rows from the start.
class _Calendar extends BillCalendarView {
  @override
  bool build() => true;
}

class _Rows extends BillCardsView {
  @override
  bool build() => false;
}
