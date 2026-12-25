import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/core/semantics_ids.dart';
import 'package:simpul/features/bills/domain/bill.dart';
import 'package:simpul/features/bills/presentation/bills_controller.dart';
import 'package:simpul/features/money_view/money_view.dart';
import 'package:simpul/features/money_view/money_view_provider.dart';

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

  testWidgets('a day on the calendar shows what falls due on it', (
    tester,
  ) async {
    await pumpApp(
      tester,
      FakeAuthRepository()..restored = fakeSession(),
      bills: FakeBillsRepository(
        bills: [
          _bill('Listrik', DateTime(2026, 12, 9)),
          _bill('Internet', DateTime(2026, 12, 20)),
        ],
      ),
      overrides: [
        moneyViewProvider.overrideWithValue(sampleMoneyView),
        billsClockProvider.overrideWithValue(() => DateTime(2026, 12, 8)),
      ],
    );
    await openPath(tester, '/bills');
    await tapId(tester, SemanticsIds.billsViewButton);
    await tapId(tester, '${SemanticsIds.billsDayItem}.2026-12-20');

    expect(find.text('Internet'), findsOneWidget);
    expect(find.text('Listrik'), findsNothing);

    await tapId(tester, SemanticsIds.billsMonthNextButton);
    expect(byId('${SemanticsIds.billsDayItem}.2027-01-09'), findsOneWidget);
  });
}
