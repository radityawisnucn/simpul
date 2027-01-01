import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/features/bills/domain/bill.dart';
import 'package:simpul/features/bills/presentation/bills_controller.dart';

Bill _bill(String currency) => Bill(
  id: currency,
  name: currency,
  kind: BillKind.expense,
  amountMinor: 1,
  cycle: BillCycle.monthly,
  nextDue: DateTime(2027),
  currency: currency,
);

void main() {
  test('what was paid counts in its month and in the base currency', () {
    final state = BillsState(
      paid: [
        (bill: _bill('IDR'), amountMinor: 100, on: DateTime(2026, 11, 30)),
        (bill: _bill('IDR'), amountMinor: 50, on: DateTime(2026, 12, 1)),
        (bill: _bill('IDR'), amountMinor: 25, on: DateTime(2026, 12, 31)),
        (bill: _bill('USD'), amountMinor: 9, on: DateTime(2026, 12, 2)),
      ],
    );

    expect(state.paidIn(DateTime(2026, 12), DateTime(2027)), 75);
    expect(state.paidIn(DateTime(2027), DateTime(2028)), 0);
    // The list still shows the one in dollars.
    expect(state.paymentsIn(DateTime(2026, 12), DateTime(2027)), hasLength(3));
  });
}
