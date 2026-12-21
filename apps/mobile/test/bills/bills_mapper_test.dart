import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/features/bills/data/bills_mapper.dart';
import 'package:simpul/features/bills/domain/bill.dart';
import 'package:simpul_api/simpul_api.dart';

import '../support/bills_fixtures.dart';

RecurringItem _item(Map<String, Object?> json) =>
    standardSerializers.deserializeWith(RecurringItem.serializer, json)!;

void main() {
  test('an expense maps its due date, cycle and account', () {
    final bill = billOf(
      _item(
        recurringJson(
          'r1',
          'Internet',
          envelopeId: 'e1',
          anchor: '2026-11-30',
          next: '2026-12-30',
          lastSettled: '2026-11-30T09:00:00Z',
        ),
      ),
    );

    expect(bill.id, 'r1');
    expect(bill.kind, BillKind.expense);
    expect(bill.amountMinor, 350000);
    expect(bill.cycle, BillCycle.monthly);
    expect(bill.nextDue, DateTime(2026, 12, 30));
    expect(bill.anchorDay, 30);
    expect(bill.accountId, 'a1');
    expect(bill.budgetId, 'e1');
    expect(bill.active, isTrue);
    expect(bill.monthlyEquivalentMinor, 350000);
    expect(bill.lastSettledAt, DateTime.utc(2026, 11, 30, 9));
  });

  test('income, a paused item and a foreign item map their gaps', () {
    final income = billOf(
      _item(recurringJson('r2', 'Gaji', kind: 'INCOME', cycle: 'WEEKLY')),
    );
    final paused = billOf(_item(recurringJson('r3', 'Gym', active: false)));
    final foreign = billOf(
      _item(recurringJson('r4', 'Cloud', monthly: null, currency: 'USD')),
    );

    expect(income.kind, BillKind.income);
    expect(income.cycle, BillCycle.weekly);
    expect(paused.active, isFalse);
    expect(foreign.monthlyEquivalentMinor, isNull);
    expect(foreign.currency, 'USD');
    expect(income.currency, 'IDR');
  });

  test('every cycle maps', () {
    for (final (wire, cycle) in [
      ('WEEKLY', BillCycle.weekly),
      ('BIWEEKLY', BillCycle.biweekly),
      ('MONTHLY', BillCycle.monthly),
      ('QUARTERLY', BillCycle.quarterly),
      ('YEARLY', BillCycle.yearly),
    ]) {
      expect(billOf(_item(recurringJson('r', 'x', cycle: wire))).cycle, cycle);
    }
  });
}
