import 'package:flutter/material.dart';
import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/core/design/loading.dart';
import 'package:simpul/app/router.dart';
import 'package:simpul/core/semantics_ids.dart';
import 'package:simpul/features/bills/domain/bill.dart';
import 'package:simpul/features/bills/presentation/bills_controller.dart';
import 'package:simpul/features/money_view/money_view_provider.dart';

import '../record/server_fixture.dart' show serverView;
import '../support/fake_auth_repository.dart';
import '../support/fake_bills_repository.dart';
import '../support/pump_app.dart';

Future<void> _tap(WidgetTester tester, String id) async {
  FocusManager.instance.primaryFocus?.unfocus();
  await tester.pumpAndSettle();
  await tester.ensureVisible(byId(id));
  await tester.pumpAndSettle();
  await tester.tap(byId(id));
  await tester.pumpAndSettle();
}

Bill _bill({
  BillKind kind = BillKind.expense,
  String? budgetId = 'e1',
  String? accountId = 'a1',
}) => Bill(
  id: 'listrik',
  name: 'Listrik',
  kind: kind,
  amountMinor: 320000,
  cycle: BillCycle.monthly,
  nextDue: DateTime(2026, 12, 9),
  anchorDay: 9,
  accountId: accountId,
  budgetId: budgetId,
  monthlyEquivalentMinor: 320000,
);

Future<void> _list(WidgetTester tester, FakeBillsRepository repo) async {
  await pumpApp(
    tester,
    FakeAuthRepository()..restored = fakeSession(),
    bills: repo,
    overrides: [
      moneyViewProvider.overrideWithValue(serverView),
      billsClockProvider.overrideWithValue(() => DateTime(2026, 12, 8)),
    ],
  );
  await openPath(tester, '/bills');
}

/// A server user on the edit form of the item.
Future<void> _edit(WidgetTester tester, FakeBillsRepository repo) async {
  await _list(tester, repo);
  await _tap(tester, '${SemanticsIds.billsItem}.listrik');
  await _tap(tester, SemanticsIds.billsCardEditButton);
}

/// A server user who opens the edit form of "listrik" as a deep link, with
/// the list still to load (or failed).
Future<ProviderContainer> _deepLink(
  WidgetTester tester,
  FakeBillsRepository repo,
) async {
  await pumpApp(
    tester,
    FakeAuthRepository()..restored = fakeSession(),
    bills: repo,
    overrides: [
      moneyViewProvider.overrideWithValue(serverView),
      billsClockProvider.overrideWithValue(() => DateTime(2026, 12, 8)),
    ],
  );
  final container = ProviderScope.containerOf(
    tester.element(find.byType(MaterialApp)),
  );
  container.read(routerProvider).go('/bills/listrik/edit');
  await tester.pump();
  await tester.pump();
  return container;
}

Future<void> _receive(WidgetTester tester, FakeBillsRepository repo) async {
  await _list(tester, repo);
  await _tap(tester, '${SemanticsIds.billsItem}.listrik');
  await _tap(tester, SemanticsIds.billsCardPayButton);
  await _tap(tester, SemanticsIds.billsPaySaveButton);
}

String _cycle(String key) => '${SemanticsIds.billFormCycleItem}.$key';

String _fieldText(WidgetTester tester, String id) => tester
    .widget<TextField>(
      find.descendant(of: byId(id), matching: find.byType(TextField)),
    )
    .controller!
    .text;

void main() {
  testWidgets('the edit form comes filled in and cannot change the kind', (
    tester,
  ) async {
    await _edit(tester, FakeBillsRepository(bills: [_bill()]));

    expect(find.text('Ubah tagihan'), findsOneWidget);
    expect(_fieldText(tester, SemanticsIds.billFormNameInput), 'Listrik');
    expect(_fieldText(tester, SemanticsIds.billFormAmountInput), '320.000');
    expect(
      byId('${SemanticsIds.billFormBudgetItem}.e1'),
      findsOneWidget,
      reason: 'the Budget of its account',
    );
    expect(byId('${SemanticsIds.billFormKindItem}.income'), findsNothing);
    expect(byId('${SemanticsIds.billFormWalletItem}.a1'), findsNothing);
  });

  testWidgets('save sends the changes once and closes', (tester) async {
    final repo = FakeBillsRepository(bills: [_bill()]);
    await _edit(tester, repo);
    await enter(tester, SemanticsIds.billFormAmountInput, '350000');
    await _tap(tester, SemanticsIds.billFormCycleButton);
    await _tap(tester, _cycle('yearly'));
    await _tap(tester, SemanticsIds.billFormSaveButton);

    final sent = repo.edited!;
    expect(repo.calls.where((c) => c.method == 'update'), hasLength(1));
    expect(sent.name, 'Listrik');
    expect(sent.amountMinor, 350000);
    expect(sent.cycle, BillCycle.yearly);
    expect(sent.budgetId, 'e1');
    expect(sent.anchorDate, isNull, reason: 'no date was picked');
    expect(byId(SemanticsIds.billFormSaveButton), findsNothing);
    expect(find.text('Listrik'), findsOneWidget);
  });

  testWidgets('the Budget can be dropped only when the item has none', (
    tester,
  ) async {
    await _edit(tester, FakeBillsRepository(bills: [_bill(budgetId: null)]));
    expect(byId('${SemanticsIds.billFormBudgetItem}.none'), findsOneWidget);
  });

  testWidgets('an item with a Budget cannot be sent back to none', (
    tester,
  ) async {
    await _edit(tester, FakeBillsRepository(bills: [_bill()]));
    expect(byId('${SemanticsIds.billFormBudgetItem}.none'), findsNothing);
  });

  testWidgets('an income has no Budget to pick', (tester) async {
    await _edit(
      tester,
      FakeBillsRepository(
        bills: [_bill(kind: BillKind.income, budgetId: null)],
      ),
    );
    expect(byId('${SemanticsIds.billFormBudgetItem}.e1'), findsNothing);
  });

  for (final (code, status, text) in [
    (
      'VERSION_CONFLICT',
      409,
      'Tagihan ini berubah. Muat ulang, lalu coba lagi.',
    ),
    (
      'NOT_FOUND',
      404,
      'Tagihan ini sudah berubah atau dihapus. Daftar sudah dimuat ulang.',
    ),
    (
      'VALIDATION_FAILED',
      400,
      'Ada isian yang tidak valid. Periksa nama, jumlah, dan tanggal mulai.',
    ),
    (
      'ENVELOPE_NOT_ALLOWED',
      400,
      'Wallet ini hanya untuk pencatatan, jadi tagihannya tidak bisa memakai Budget.',
    ),
  ]) {
    testWidgets('$code shows its message and the form stays', (tester) async {
      final repo = FakeBillsRepository(bills: [_bill()]);
      await _edit(tester, repo);
      repo.writeError = problemError(status, code);
      await _tap(tester, SemanticsIds.billFormSaveButton);

      expect(find.text(text), findsOneWidget);
      expect(byId(SemanticsIds.billFormSaveButton), findsOneWidget);
    });
  }

  testWidgets('a lost connection says to try again', (tester) async {
    final repo = FakeBillsRepository(bills: [_bill()]);
    await _edit(tester, repo);
    repo.writeError = Exception('offline');
    await _tap(tester, SemanticsIds.billFormSaveButton);

    expect(find.text('Gagal terhubung ke server. Coba lagi.'), findsOneWidget);
    expect(byId(SemanticsIds.billFormSaveButton), findsOneWidget);
  });

  testWidgets('a picked date is sent as the new anchor', (tester) async {
    final repo = FakeBillsRepository(bills: [_bill()]);
    await _edit(tester, repo);
    await _tap(tester, SemanticsIds.billFormStartButton);
    await _tap(tester, '${SemanticsIds.billFormDayItem}.2026-12-20');
    await _tap(tester, SemanticsIds.billFormSaveButton);

    expect(repo.edited!.anchorDate, DateTime(2026, 12, 20));
  });

  testWidgets('marking an income received opens Allocate for its account', (
    tester,
  ) async {
    final repo = FakeBillsRepository(
      bills: [_bill(kind: BillKind.income, budgetId: null)],
    );
    await _receive(tester, repo);

    expect(repo.calls.single.method, 'settle');
    expect(find.text('Bagikan pemasukan'), findsOneWidget);
  });

  testWidgets('the day of a payment is picked in the sheet', (tester) async {
    final repo = FakeBillsRepository(bills: [_bill()]);
    await _list(tester, repo);
    await _tap(tester, '${SemanticsIds.billsItem}.listrik');
    await _tap(tester, SemanticsIds.billsCardPayButton);
    await _tap(tester, SemanticsIds.billsPayDateButton);
    expect(find.byType(DatePickerDialog), findsNothing);
    await _tap(tester, '${SemanticsIds.billsPayDayItem}.2026-12-05');
    await _tap(tester, SemanticsIds.billsPaySaveButton);

    final at = repo.calls.single;
    expect(at.method, 'settle');
    expect(DateUtils.dateOnly(at.at!.toLocal()), DateTime(2026, 12, 5));
  });

  testWidgets('paying an expense does not open Allocate', (tester) async {
    final repo = FakeBillsRepository(bills: [_bill()]);
    await _receive(tester, repo);

    expect(repo.calls.single.method, 'settle');
    expect(find.text('Bagikan pemasukan'), findsNothing);
  });

  testWidgets('a failed receipt does not open Allocate', (tester) async {
    final repo = FakeBillsRepository(
      bills: [_bill(kind: BillKind.income, budgetId: null)],
    )..settleError = problemError(409, 'RECURRING_PAUSED');
    await _receive(tester, repo);

    expect(find.text('Bagikan pemasukan'), findsNothing);
  });

  testWidgets('a rate limit on Paid says how long to wait', (tester) async {
    final repo = FakeBillsRepository(bills: [_bill()])
      ..settleError = problemError(429, 'RATE_LIMITED', retryAfter: '30');
    await _receive(tester, repo);

    expect(
      find.text('Terlalu banyak percobaan. Coba lagi dalam 30 detik.'),
      findsOneWidget,
    );
  });

  testWidgets('an income on a tracking Wallet has nothing to allocate', (
    tester,
  ) async {
    final repo = FakeBillsRepository(
      bills: [_bill(kind: BillKind.income, budgetId: null, accountId: 't1')],
    );
    await _receive(tester, repo);

    expect(repo.calls.single.method, 'settle');
    expect(find.text('Bagikan pemasukan'), findsNothing);
  });

  testWidgets('a deep link waits for the list instead of saying gone', (
    tester,
  ) async {
    final repo = FakeBillsRepository(bills: [_bill()])..gate = Completer();
    await _deepLink(tester, repo);

    expect(
      find.byType(Loading),
      // The form's, and Bills' own under the sheet.
      findsWidgets,
    );
    expect(find.textContaining('sudah berubah atau dihapus'), findsNothing);

    repo.gate!.complete();
    await tester.pumpAndSettle();
    expect(_fieldText(tester, SemanticsIds.billFormNameInput), 'Listrik');
  });

  testWidgets('a deep link whose list failed offers a retry', (tester) async {
    final repo = FakeBillsRepository(bills: [_bill()])
      ..listError = Exception('offline');
    await _deepLink(tester, repo);
    await tester.pumpAndSettle();

    expect(byId(SemanticsIds.billsLoadErrorText), findsOneWidget);
    expect(find.textContaining('sudah berubah atau dihapus'), findsNothing);

    repo.listError = null;
    await _tap(tester, SemanticsIds.billsRetryButton);
    expect(_fieldText(tester, SemanticsIds.billFormNameInput), 'Listrik');
  });

  testWidgets('a deep link to an id that is not there says gone', (
    tester,
  ) async {
    await _deepLink(tester, FakeBillsRepository());
    await tester.pumpAndSettle();

    expect(find.textContaining('sudah berubah atau dihapus'), findsOneWidget);
  });
}
