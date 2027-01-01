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
  await tester.ensureVisible(group);
  await tester.pumpAndSettle();
}

Finder _tile(String text) => textIn('${SemanticsIds.homeTile}.bills', text);

void main() {
  testWidgets('counts what is due within 7 days or late, and opens Bills', (
    tester,
  ) async {
    await _home(tester, [
      _bill('c', 7),
      _bill('d', 8),
      _bill('a', -2),
      _bill('gaji', 1, kind: BillKind.income),
      _bill('gym', 2, active: false),
    ]);

    // Two of 100.000: not eight days away, not income, not paused.
    expect(_tile('Rp 200.000'), findsOneWidget);
    expect(_tile('a · 2 hari lewat'), findsOneWidget);

    await tester.tap(byId('${SemanticsIds.homeTile}.bills'));
    await tester.pumpAndSettle();
    expect(byId(SemanticsIds.billsAddButton), findsOneWidget);
  });
}
