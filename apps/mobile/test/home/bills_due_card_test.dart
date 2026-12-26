import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/core/semantics_ids.dart';
import 'package:simpul/features/bills/domain/bill.dart';
import 'package:simpul/features/bills/presentation/bills_controller.dart';
import 'package:simpul/features/money_view/money_view.dart';
import 'package:simpul/features/money_view/money_view_provider.dart';

import '../support/fake_auth_repository.dart';
import '../support/fake_bills_repository.dart';
import '../support/pump_app.dart';

Bill _bill(
  String id,
  int days, {
  BillKind kind = BillKind.expense,
  bool active = true,
}) => Bill(
  id: id,
  name: id,
  kind: kind,
  amountMinor: 100000,
  cycle: BillCycle.monthly,
  nextDue: DateTime(2026, 12, 8 + days),
  active: active,
);

Future<void> _home(WidgetTester tester, List<Bill> bills) async {
  await pumpApp(
    tester,
    FakeAuthRepository()..restored = fakeSession(),
    bills: FakeBillsRepository(bills: bills),
    overrides: [
      moneyViewProvider.overrideWithValue(sampleMoneyView),
      billsClockProvider.overrideWithValue(() => DateTime(2026, 12, 8)),
    ],
  );
  final group = byId('${SemanticsIds.homeTile}.bills');
  if (group.evaluate().isEmpty) return;
  await tester.ensureVisible(group);
  await tester.pumpAndSettle();
  await tester.tap(group);
  await tester.pumpAndSettle();
}

String _item(String id) => '${SemanticsIds.homeBillsItem}.$id';

void main() {
  testWidgets('lists what is due within 7 days or overdue, soonest first', (
    tester,
  ) async {
    await _home(tester, [
      _bill('c', 7),
      _bill('d', 8),
      _bill('b', 3),
      _bill('a', -2),
      _bill('g', 1),
      _bill('gaji', 1, kind: BillKind.income),
      _bill('gym', 2, active: false),
    ]);

    expect(byId(_item('a')), findsOneWidget);
    expect(byId(_item('g')), findsOneWidget);
    expect(byId(_item('b')), findsOneWidget);
    expect(byId(_item('c')), findsOneWidget);
    // Four of 100.000.
    expect(
      textIn('${SemanticsIds.homeTile}.bills', 'Rp 400.000'),
      findsOneWidget,
    );
    expect(byId(_item('d')), findsNothing, reason: 'eight days away');
    expect(byId(_item('gaji')), findsNothing, reason: 'income');
    expect(byId(_item('gym')), findsNothing, reason: 'paused');
    expect(
      tester.getTopLeft(byId(_item('a'))).dy,
      lessThan(tester.getTopLeft(byId(_item('g'))).dy),
    );
  });

  testWidgets('seven days away still counts', (tester) async {
    await _home(tester, [_bill('c', 7)]);

    expect(byId(_item('c')), findsOneWidget);
  });

  testWidgets('without a bill that is due the tile says so and opens Bills', (
    tester,
  ) async {
    await _home(tester, [_bill('d', 8)]);

    expect(byId(SemanticsIds.homeBillsAllButton), findsNothing);
    expect(byId(SemanticsIds.billsAddButton), findsOneWidget);
  });

  testWidgets('See all opens Bills', (tester) async {
    await _home(tester, [_bill('a', -2)]);
    await tester.ensureVisible(byId(SemanticsIds.homeBillsAllButton));
    await tester.pumpAndSettle();
    await tester.tap(byId(SemanticsIds.homeBillsAllButton));
    await tester.pumpAndSettle();

    expect(byId(SemanticsIds.billsAddButton), findsOneWidget);
  });
}
