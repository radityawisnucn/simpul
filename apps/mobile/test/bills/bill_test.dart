import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/features/bills/domain/bill.dart';

Bill _bill(
  String id,
  DateTime due, {
  BillKind kind = BillKind.expense,
  int amount = 1000,
  BillCycle cycle = BillCycle.monthly,
}) => Bill(
  id: id,
  name: id,
  kind: kind,
  amountMinor: amount,
  cycle: cycle,
  nextDue: due,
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

  group('groupBills', () {
    final today = DateTime(2026, 12, 8);

    test('splits by due date and keeps income apart, each sorted', () {
      final groups = groupBills([
        _bill('later', DateTime(2027, 1, 10)),
        _bill('soon2', DateTime(2026, 12, 18)),
        _bill('late', DateTime(2026, 12, 5)),
        _bill('soon1', DateTime(2026, 12, 9)),
        _bill('pay', DateTime(2026, 12, 25), kind: BillKind.income),
      ], today);

      expect(groups.overdue.map((b) => b.id), ['late']);
      expect(groups.soon.map((b) => b.id), ['soon1', 'soon2']);
      expect(groups.later.map((b) => b.id), ['later']);
      expect(groups.income.map((b) => b.id), ['pay']);
    });

    test('a bill due today is soon, not overdue', () {
      final groups = groupBills([_bill('t', today)], today);
      expect(groups.overdue, isEmpty);
      expect(groups.soon.single.id, 't');
    });

    test('day 30 is still soon and day 31 is later', () {
      final groups = groupBills([
        _bill('d30', DateTime(2027, 1, 7)),
        _bill('d31', DateTime(2027, 1, 8)),
      ], today);
      expect(groups.soon.single.id, 'd30');
      expect(groups.later.single.id, 'd31');
    });
  });

  group('unpaidThisMonth', () {
    test('sums expenses due this month or overdue, never income', () {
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
        670,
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
