import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/features/bills/data/sample_bills_repository.dart';
import 'package:simpul/features/bills/domain/bill.dart';

Bill _bill(
  String id,
  DateTime due, {
  BillKind kind = BillKind.expense,
  int amount = 100000,
}) => Bill(
  id: id,
  name: id,
  kind: kind,
  amountMinor: amount,
  cycle: BillCycle.monthly,
  nextDue: due,
  monthlyEquivalentMinor: amount,
);

void main() {
  final today = DateTime(2026, 12, 21);

  test('update changes the item in memory and the monthly total', () async {
    final repo = SampleBillsRepository(
      seed: [_bill('a', today)],
      now: () => today,
    );

    await repo.update(
      'a',
      const BillEdit(name: 'B', amountMinor: 120000, cycle: BillCycle.yearly),
    );

    final list = await repo.list();
    expect(list.bills.single.name, 'B');
    expect(list.bills.single.nextDue, today, reason: 'no new anchor');
    expect(list.monthlyTotalMinor, 10000);
  });

  test('list totals the active expenses only', () async {
    final repo = SampleBillsRepository(
      seed: [
        _bill('a', today),
        _bill('b', today, amount: 50000),
        _bill('in', today, kind: BillKind.income, amount: 900000),
        _bill('off', today).copyWith(active: false),
      ],
      now: () => today,
    );

    final list = await repo.list();

    expect(list.monthlyTotalMinor, 150000);
    expect(list.bills, hasLength(4));
  });

  test(
    'create appends with a new id and the anchor as the first due date',
    () async {
      final repo = SampleBillsRepository(seed: const [], now: () => today);

      final made = await repo.create(
        BillInput(
          kind: BillKind.expense,
          name: 'Gym',
          amountMinor: 200000,
          accountId: 's1',
          cycle: BillCycle.monthly,
          anchorDate: DateTime(2026, 12, 28),
        ),
      );

      expect(made.id, isNotEmpty);
      expect(made.nextDue, DateTime(2026, 12, 28));
      expect((await repo.list()).bills.single.name, 'Gym');
    },
  );

  test(
    'settle moves the due date one cycle and counts a paid expense',
    () async {
      final repo = SampleBillsRepository(
        seed: [_bill('a', DateTime(2026, 12, 20))],
        now: () => today,
      );

      await repo.settle(
        'a',
        amountMinor: 90000,
        occurredAt: today,
        idempotencyKey: 'k',
      );

      final bill = (await repo.list()).bills.single;
      expect(bill.nextDue, DateTime(2027, 1, 20));
      final paid = repo.paid.single;
      expect((paid.bill.id, paid.amountMinor, paid.on), ('a', 90000, today));
    },
  );

  test('setActive and delete change the list', () async {
    final repo = SampleBillsRepository(
      seed: [_bill('a', today)],
      now: () => today,
    );

    expect((await repo.setActive('a', false)).active, isFalse);
    await repo.delete('a');
    expect((await repo.list()).bills, isEmpty);
  });
}
