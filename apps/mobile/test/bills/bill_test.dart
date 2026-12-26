import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/features/bills/domain/bill.dart';

Bill _bill(
  String id,
  DateTime due, {
  BillKind kind = BillKind.expense,
  int amount = 1000,
  BillCycle cycle = BillCycle.monthly,
  bool active = true,
}) => Bill(
  id: id,
  name: id,
  kind: kind,
  amountMinor: amount,
  cycle: cycle,
  nextDue: due,
  active: active,
);

void main() {
  group('advanceDue', () {
    test('a monthly bill keeps its day, clamped to a short month', () {
      expect(
        advanceDue(DateTime(2027, 1, 31), BillCycle.monthly),
        DateTime(2027, 2, 28),
      );
      expect(
        advanceDue(DateTime(2028, 1, 31), BillCycle.monthly),
        DateTime(2028, 2, 29),
      );
    });

    test('the day comes back after a short month', () {
      // The anchor is the 31st, so Feb 28 is followed by Mar 31.
      final anchor = Bill(
        id: 'a',
        name: 'a',
        kind: BillKind.expense,
        amountMinor: 1,
        cycle: BillCycle.monthly,
        nextDue: DateTime(2027, 2, 28),
        anchorDay: 31,
      );
      expect(anchor.nextAfter(), DateTime(2027, 3, 31));
    });

    test('weekly and biweekly add whole days', () {
      expect(
        advanceDue(DateTime(2026, 12, 28), BillCycle.weekly),
        DateTime(2027, 1, 4),
      );
      expect(
        advanceDue(DateTime(2026, 12, 28), BillCycle.biweekly),
        DateTime(2027, 1, 11),
      );
    });

    test('quarterly adds three months, yearly one year', () {
      expect(
        advanceDue(DateTime(2026, 11, 30), BillCycle.quarterly),
        DateTime(2027, 2, 28),
      );
      expect(
        advanceDue(DateTime(2028, 2, 29), BillCycle.yearly),
        DateTime(2029, 2, 28),
      );
    });
  });

  group('billsOfMonth', () {
    final today = DateTime(2026, 12, 8);
    final december = DateTime(2026, 12);

    test('this month: overdue first, then what is still due in it', () {
      final month = billsOfMonth(
        [
          _bill('jan', DateTime(2027, 1, 1)),
          _bill('dec', DateTime(2026, 12, 31)),
          _bill('late', DateTime(2026, 11, 28)),
          _bill('pay', DateTime(2026, 12, 25), kind: BillKind.income),
          _bill('off', DateTime(2026, 12, 9), active: false),
        ],
        december,
        today,
      );

      expect(month.toPay.map((d) => d.bill.id), ['late', 'dec']);
      expect(month.later.map((d) => d.bill.id), ['jan']);
      expect(month.income.map((d) => d.bill.id), ['pay']);
      expect(month.paused.map((d) => d.bill.id), ['off']);
    });

    test('a weekly bill is one row that says how often', () {
      final month = billsOfMonth(
        [_bill('w', DateTime(2026, 12, 10), cycle: BillCycle.weekly)],
        december,
        today,
      );
      expect(month.toPay.single.times, 4);
      expect(month.toPay.single.on, DateTime(2026, 12, 10));
    });

    test('a year counts a monthly bill in every month of it', () {
      final year = billsIn(
        [
          _bill('m', DateTime(2026, 12, 9)),
          _bill('y', DateTime(2027, 6, 1), cycle: BillCycle.yearly),
        ],
        DateTime(2027),
        DateTime(2028),
        today,
      );
      expect(
        [for (final d in year.toPay) (d.bill.id, d.on.month, d.times)],
        [('m', 1, 12), ('y', 6, 1)],
      );
    });

    test('another month has only what falls due in it', () {
      final month = billsOfMonth(
        [
          _bill('m', DateTime(2026, 12, 31)),
          _bill('w', DateTime(2026, 12, 10), cycle: BillCycle.weekly),
          _bill('q', DateTime(2026, 12, 9), cycle: BillCycle.quarterly),
          _bill('off', DateTime(2026, 12, 9), active: false),
        ],
        DateTime(2027, 1),
        today,
      );

      expect(
        [for (final d in month.toPay) (d.bill.id, d.on.day, d.times)],
        [('w', 7, 4), ('m', 31, 1)],
      );
      expect(month.later, isEmpty);
      expect(month.paused, isEmpty);
    });
  });

  group('unpaidThisMonth', () {
    test('sums every date overdue or due this month, never income', () {
      final today = DateTime(2026, 12, 8);
      expect(
        unpaidThisMonth(
          [
            _bill('late', DateTime(2026, 11, 28), amount: 350),
            _bill('dec', DateTime(2026, 12, 31), amount: 320),
            _bill('jan', DateTime(2027, 1, 1), amount: 999),
            _bill(
              'pay',
              DateTime(2026, 12, 25),
              kind: BillKind.income,
              amount: 7,
            ),
          ],
          today,
          'IDR',
        ),
        // The late one is due again on the 28th.
        1020,
      );
    });

    test('counts every time a weekly bill is due in the month', () {
      expect(
        unpaidThisMonth(
          [
            _bill(
              'w',
              DateTime(2026, 12, 3),
              amount: 10,
              cycle: BillCycle.weekly,
            ),
          ],
          DateTime(2026, 12, 8),
          'IDR',
        ),
        50,
      );
    });

    test('leaves out an item in another currency', () {
      final today = DateTime(2026, 12, 8);
      expect(
        unpaidThisMonth(
          [
            _bill('idr', DateTime(2026, 12, 9), amount: 500),
            Bill(
              id: 'usd',
              name: 'usd',
              kind: BillKind.expense,
              amountMinor: 350,
              cycle: BillCycle.monthly,
              nextDue: DateTime(2026, 12, 9),
              currency: 'USD',
            ),
          ],
          today,
          'IDR',
        ),
        500,
      );
    });
  });
}
