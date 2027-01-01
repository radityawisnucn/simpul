import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/core/design/loading.dart';
import 'package:simpul/core/semantics_ids.dart';
import 'package:simpul/features/bills/domain/bill.dart';
import 'package:simpul/features/bills/presentation/bills_controller.dart';
import 'package:simpul/features/bills/presentation/found_bills.dart';
import 'package:simpul/features/money_view/money_view.dart';
import 'package:simpul/features/money_view/money_view_provider.dart';
import 'package:simpul_api/simpul_api.dart'
    show Currency, JournalListItem, JournalListItemTypeEnum, JournalPosting;

import '../support/fake_auth_repository.dart';
import '../support/fake_bills_repository.dart';
import '../support/fake_money_repository.dart';
import '../support/pump_app.dart';

Future<void> _tap(WidgetTester tester, String id) async {
  await tester.ensureVisible(byId(id));
  await tester.pumpAndSettle();
  await tester.tap(byId(id));
  await tester.pumpAndSettle();
}

Bill _bill(
  String id,
  int days, {
  BillKind kind = BillKind.expense,
  bool active = true,
  int amount = 320000,
}) => Bill(
  id: id,
  name: id,
  kind: kind,
  amountMinor: amount,
  cycle: BillCycle.monthly,
  nextDue: DateTime(2026, 12, 8 + days),
  active: active,
  monthlyEquivalentMinor: amount,
);

/// Nothing waved away yet; the phone's storage does not answer in a test.
class _Waved extends WavedBills {
  @override
  Future<Set<String>> build() async => {};
}

/// A server user on the Bills screen, the clock fixed on 8 Dec 2026.
Future<ProviderContainer> _open(
  WidgetTester tester,
  FakeBillsRepository repo, {
  FakeMoneyRepository? money,
}) async {
  await pumpApp(
    tester,
    FakeAuthRepository()..restored = fakeSession(),
    bills: repo,
    money: money,
    overrides: [
      moneyViewProvider.overrideWithValue(sampleMoneyView),
      wavedBillsProvider.overrideWith(_Waved.new),
      billsClockProvider.overrideWithValue(() => DateTime(2026, 12, 8)),
    ],
  );
  await openPath(tester, '/bills');
  return ProviderScope.containerOf(tester.element(find.byType(MaterialApp)));
}

String _row(String id) => '${SemanticsIds.billsItem}.$id';

void main() {
  testWidgets('what was paid like a bill is offered as one', (tester) async {
    tester.view.physicalSize = const Size(800, 1600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    JournalListItem paid(String note, DateTime on) => JournalListItem(
      (b) => b
        ..id = '$note${on.month}'
        ..type = JournalListItemTypeEnum.EXPENSE
        ..occurredAt = on.toUtc()
        ..note = note
        ..postings.add(
          JournalPosting(
            (p) => p
              ..accountId = 'a1'
              ..amountMinor = -54990
              ..currency = Currency.IDR,
          ),
        ),
    );
    final money = FakeMoneyRepository()
      ..spanJournals = [
        paid('Spotify', DateTime(2026, 11, 20, 12)),
        paid('Netflix', DateTime(2026, 11, 25, 12)),
        paid('Makan siang', DateTime(2026, 12, 1, 12)),
      ];
    final container = await _open(tester, FakeBillsRepository(), money: money);
    const row = SemanticsIds.billsFoundItem;
    expect(textIn('$row.0', 'Spotify'), findsOneWidget);
    expect(textIn('$row.1', 'Netflix'), findsOneWidget);
    expect(byId('$row.2'), findsNothing);

    // Also while there is no bill at all yet.
    expect(byId(SemanticsIds.billsEmptyText), findsOneWidget);
    await _tap(tester, '${SemanticsIds.billsFoundWaveButton}.0');
    expect(textIn('$row.0', 'Netflix'), findsOneWidget);
    expect(container.read(wavedBillsProvider).value, {'Spotify'});

    // The form starts with what was found.
    await _tap(tester, '$row.0');
    expect(textIn(SemanticsIds.billFormAmountInput, '54.990'), findsOneWidget);
    expect(textIn(SemanticsIds.billFormNameInput, 'Netflix'), findsOneWidget);
  });

  testWidgets('a skeleton shows while the list loads', (tester) async {
    final repo = FakeBillsRepository()..gate = Completer();
    await pumpApp(
      tester,
      FakeAuthRepository()..restored = fakeSession(),
      bills: repo,
      overrides: [moneyViewProvider.overrideWithValue(sampleMoneyView)],
    );
    await _tap(tester, SemanticsIds.homeAvatarButton);
    await tester.tap(byId(SemanticsIds.spaceBillsButton));
    await tester.pump();
    await tester.pump();

    expect(find.byType(Loading), findsOneWidget);
    repo.gate!.complete();
    await tester.pumpAndSettle();
    expect(find.byType(Loading), findsNothing);
  });

  testWidgets('a list that takes too long can be asked for again', (
    tester,
  ) async {
    final repo = FakeBillsRepository(bills: [_bill('listrik', 1)]);
    final slow = repo.gate = Completer<void>();
    await _open(tester, repo);
    expect(byId(SemanticsIds.loadingSlowText), findsOneWidget);
    expect(repo.lists, 1, reason: 'nothing is asked for on its own');

    repo.gate = null;
    await _tap(tester, SemanticsIds.loadingRetryButton);
    expect(repo.lists, 2);
    expect(byId(_row('listrik')), findsOneWidget);
    slow.complete();
    await tester.pumpAndSettle();
    expect(byId(_row('listrik')), findsOneWidget);
  });

  testWidgets('a late answer takes the place of the message by itself', (
    tester,
  ) async {
    final repo = FakeBillsRepository(bills: [_bill('listrik', 1)]);
    final slow = repo.gate = Completer<void>();
    await _open(tester, repo);
    slow.complete();
    await tester.pumpAndSettle();
    expect(byId(SemanticsIds.loadingSlowText), findsNothing);
    expect(byId(_row('listrik')), findsOneWidget);
  });

  testWidgets('a failed load offers a retry that reloads', (tester) async {
    final repo = FakeBillsRepository(bills: [_bill('listrik', 1)])
      ..listError = Exception('offline');
    await _open(tester, repo);

    expect(byId(SemanticsIds.billsLoadErrorText), findsOneWidget);
    repo.listError = null;
    await _tap(tester, SemanticsIds.billsRetryButton);

    expect(byId(_row('listrik')), findsOneWidget);
  });

  testWidgets('the monthly total is the server figure', (tester) async {
    final repo = FakeBillsRepository(bills: [_bill('listrik', 1)])
      ..monthlyTotalMinor = 739000;
    await _open(tester, repo);

    expect(textIn(SemanticsIds.billsMonthlyText, 'Rp 739.000'), findsOneWidget);
    expect(byId(SemanticsIds.billsMonthlyNoteText), findsNothing);
  });

  testWidgets('a foreign item is said to be left out of the total', (
    tester,
  ) async {
    final repo = FakeBillsRepository(bills: [_bill('listrik', 1)])
      ..excludesForeign = true;
    await _open(tester, repo);

    expect(byId(SemanticsIds.billsMonthlyNoteText), findsOneWidget);
  });

  testWidgets('a paused item sits apart and is not settled by a tap', (
    tester,
  ) async {
    final repo = FakeBillsRepository(
      bills: [_bill('listrik', 1), _bill('gym', -5, active: false)],
    );
    await _open(tester, repo);

    expect(find.text('Dijeda'), findsOneWidget);
    expect(
      find.textContaining('lewat'),
      findsNothing,
      reason: 'paused is not late',
    );
    await _tap(tester, _row('gym'));
    expect(byId(SemanticsIds.billsResumeAction), findsOneWidget);
    expect(byId(SemanticsIds.billsPayAction), findsNothing);
  });

  testWidgets('mark paid settles through the repository once', (tester) async {
    final repo = FakeBillsRepository(bills: [_bill('listrik', 1)]);
    await _open(tester, repo);

    await _tap(tester, _row('listrik'));
    await _tap(tester, SemanticsIds.billsCardPayButton);
    await _tap(tester, SemanticsIds.billsPaySaveButton);

    final call = repo.calls.single;
    expect(call.method, 'settle');
    expect(call.id, 'listrik');
    expect(call.amountMinor, 320000);
    expect(call.key, isNotEmpty);
    expect(repo.lists, 2, reason: 'the list is read again');
  });

  testWidgets('another amount can become the bill\'s own', (tester) async {
    final repo = FakeBillsRepository(bills: [_bill('listrik', 1)]);
    await _open(tester, repo);
    await _tap(tester, _row('listrik'));
    await _tap(tester, SemanticsIds.billsCardPayButton);
    // Nothing to offer while the amount is the bill's.
    expect(byId(SemanticsIds.billsPayUpdateSwitch), findsNothing);

    await enter(tester, SemanticsIds.billsPayAmountInput, '350000');
    await tester.pump();
    await _tap(tester, SemanticsIds.billsPayUpdateSwitch);
    await _tap(tester, SemanticsIds.billsPaySaveButton);

    expect(repo.calls.map((c) => c.method), ['settle', 'update']);
    expect(repo.edited!.amountMinor, 350000);
    expect(repo.edited!.anchorDate, isNull, reason: 'the due date stays');
    expect(repo.bills.single.nextDue, DateTime(2027, 1, 9));
  });

  testWidgets('another amount alone leaves the bill as it is', (tester) async {
    final repo = FakeBillsRepository(bills: [_bill('listrik', 1)]);
    await _open(tester, repo);
    await _tap(tester, _row('listrik'));
    await _tap(tester, SemanticsIds.billsCardPayButton);
    await enter(tester, SemanticsIds.billsPayAmountInput, '350000');
    await _tap(tester, SemanticsIds.billsPaySaveButton);

    expect(repo.calls.single.method, 'settle');
    expect(repo.bills.single.amountMinor, 320000);
  });

  testWidgets('a payment stands when the bill could not be changed', (
    tester,
  ) async {
    final repo = FakeBillsRepository(bills: [_bill('listrik', 1)])
      ..writeError = Exception('offline');
    await _open(tester, repo);
    await _tap(tester, _row('listrik'));
    await _tap(tester, SemanticsIds.billsCardPayButton);
    await enter(tester, SemanticsIds.billsPayAmountInput, '350000');
    await tester.pump();
    await _tap(tester, SemanticsIds.billsPayUpdateSwitch);
    await _tap(tester, SemanticsIds.billsPaySaveButton);

    expect(
      find.text('Pembayaran tersimpan, tapi nominal tagihan belum berubah.'),
      findsOneWidget,
    );
    expect(byId('${SemanticsIds.billsPaidItem}.listrik'), findsOneWidget);
  });

  testWidgets('a paused answer says so and reloads the list', (tester) async {
    final repo = FakeBillsRepository(bills: [_bill('listrik', 1)]);
    await _open(tester, repo);
    repo.bills = [_bill('listrik', 1, active: false)];
    repo.settleError = problemError(409, 'RECURRING_PAUSED');

    await _tap(tester, _row('listrik'));
    await _tap(tester, SemanticsIds.billsCardPayButton);
    await _tap(tester, SemanticsIds.billsPaySaveButton);

    expect(
      find.text(
        'Tagihan ini sedang dijeda. Lanjutkan dulu, lalu tandai dibayar.',
      ),
      findsOneWidget,
    );
    expect(find.text('Dijeda'), findsOneWidget);
  });

  testWidgets('an item in another currency is shown and settled in it', (
    tester,
  ) async {
    final repo = FakeBillsRepository(
      bills: [
        Bill(
          id: 'netflix',
          name: 'netflix',
          kind: BillKind.expense,
          amountMinor: 350,
          cycle: BillCycle.monthly,
          nextDue: DateTime(2026, 12, 9),
          currency: 'USD',
        ),
      ],
    );
    await _open(tester, repo);

    expect(find.text('US\$3,50'), findsOneWidget);
    await _tap(tester, _row('netflix'));
    await _tap(tester, SemanticsIds.billsCardPayButton);
    await _tap(tester, SemanticsIds.billsPaySaveButton);

    expect(repo.calls.single.amountMinor, 350);
  });

  testWidgets('a retry after a timeout keeps the key', (tester) async {
    final repo = FakeBillsRepository(bills: [_bill('listrik', 1)]);
    await _open(tester, repo);
    repo.settleError = Exception('timeout');

    await _tap(tester, _row('listrik'));
    await _tap(tester, SemanticsIds.billsCardPayButton);
    await _tap(tester, SemanticsIds.billsPaySaveButton);
    repo.settleError = null;
    // The message lies over the row until it goes.
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    // Not paid, so the card is still open.
    await _tap(tester, SemanticsIds.billsCardPayButton);
    await _tap(tester, SemanticsIds.billsPaySaveButton);

    expect(repo.calls, hasLength(2));
    expect(repo.calls[1].key, repo.calls[0].key);
    expect(repo.calls[1].at, repo.calls[0].at);
  });
}
