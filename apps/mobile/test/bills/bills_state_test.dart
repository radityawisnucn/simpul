import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/features/bills/presentation/bills_controller.dart';

void main() {
  test('what was paid counts only in the month it was paid', () {
    final state = BillsState(
      paid: [
        (amountMinor: 100, on: DateTime(2026, 11, 30)),
        (amountMinor: 50, on: DateTime(2026, 12, 1)),
        (amountMinor: 25, on: DateTime(2026, 12, 31)),
      ],
    );

    expect(state.paidInMonth(DateTime(2026, 12, 8)), 75);
    expect(state.paidInMonth(DateTime(2027, 1, 2)), 0);
  });
}
