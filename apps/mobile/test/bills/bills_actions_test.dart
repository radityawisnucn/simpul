import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/core/semantics_ids.dart';
import 'package:simpul/features/bills/domain/bill.dart';
import 'package:simpul/features/bills/presentation/bills_controller.dart';
import 'package:simpul/features/money_view/money_view.dart';
import 'package:simpul/features/money_view/money_view_provider.dart';

import '../support/fake_auth_repository.dart';
import '../support/fake_bills_repository.dart';
import '../support/pump_app.dart';

Future<void> _tap(WidgetTester tester, String id) async {
  await tester.ensureVisible(byId(id));
  await tester.pumpAndSettle();
  await tester.tap(byId(id));
  await tester.pumpAndSettle();
}

Bill _bill(String id, int days, {bool active = true}) => Bill(
  id: id,
  name: id,
  kind: BillKind.expense,
  amountMinor: 320000,
  cycle: BillCycle.monthly,
  nextDue: DateTime(2026, 12, 8 + days),
  active: active,
  monthlyEquivalentMinor: 320000,
);

Future<void> _open(WidgetTester tester, FakeBillsRepository repo) async {
  await pumpApp(
    tester,
    FakeAuthRepository()..restored = fakeSession(),
    bills: repo,
    overrides: [
      moneyViewProvider.overrideWithValue(sampleMoneyView),
      billsClockProvider.overrideWithValue(() => DateTime(2026, 12, 8)),
    ],
  );
  await _tap(tester, SemanticsIds.homeAvatarButton);
  await _tap(tester, SemanticsIds.moreBillsButton);
}

String _more(String id) => '${SemanticsIds.billsMoreButton}.$id';

void main() {
  testWidgets('the row menu pauses an item and it moves to Paused', (
    tester,
  ) async {
    final repo = FakeBillsRepository(bills: [_bill('listrik', 1)]);
    await _open(tester, repo);
    expect(find.text('Dijeda'), findsNothing);

    await _tap(tester, _more('listrik'));
    await _tap(tester, SemanticsIds.billsPauseAction);

    expect(repo.calls.single.method, 'setActive');
    expect(repo.bills.single.active, isFalse);
    expect(find.text('Dijeda'), findsOneWidget);
  });

  testWidgets('resume brings a paused item back', (tester) async {
    final repo = FakeBillsRepository(bills: [_bill('gym', 3, active: false)]);
    await _open(tester, repo);

    await _tap(tester, _more('gym'));
    expect(byId(SemanticsIds.billsPauseAction), findsNothing);
    await _tap(tester, SemanticsIds.billsResumeAction);

    expect(repo.bills.single.active, isTrue);
    expect(find.text('Dijeda'), findsNothing);
    expect(find.text('Segera'), findsOneWidget);
  });

  testWidgets('delete asks first and then removes the item', (tester) async {
    final repo = FakeBillsRepository(bills: [_bill('listrik', 1)]);
    await _open(tester, repo);

    await _tap(tester, _more('listrik'));
    await _tap(tester, SemanticsIds.billsDeleteAction);
    expect(find.text('Hapus tagihan ini?'), findsOneWidget);
    expect(repo.calls, isEmpty, reason: 'nothing before the confirmation');
    await _tap(tester, SemanticsIds.billsDeleteConfirmButton);

    expect(repo.calls.single.method, 'delete');
    expect(repo.bills, isEmpty);
    expect(byId('${SemanticsIds.billsItem}.listrik'), findsNothing);
  });

  testWidgets('cancelling the confirmation keeps the item', (tester) async {
    final repo = FakeBillsRepository(bills: [_bill('listrik', 1)]);
    await _open(tester, repo);

    await _tap(tester, _more('listrik'));
    await _tap(tester, SemanticsIds.billsDeleteAction);
    await _tap(tester, SemanticsIds.billsDeleteCancelButton);

    expect(repo.calls, isEmpty);
    expect(repo.bills, hasLength(1));
  });

  testWidgets('a pause that finds the item gone says so and reloads', (
    tester,
  ) async {
    final repo = FakeBillsRepository(bills: [_bill('listrik', 1)]);
    await _open(tester, repo);
    repo.writeError = problemError(404, 'NOT_FOUND');
    repo.bills = [];

    await _tap(tester, _more('listrik'));
    await _tap(tester, SemanticsIds.billsPauseAction);

    expect(
      find.text(
        'Tagihan ini sudah berubah atau dihapus. Daftar sudah dimuat ulang.',
      ),
      findsOneWidget,
    );
    expect(byId('${SemanticsIds.billsItem}.listrik'), findsNothing);
  });
}
