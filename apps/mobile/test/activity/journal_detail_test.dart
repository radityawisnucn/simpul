import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/core/semantics_ids.dart';
import 'package:simpul/features/money_view/money_view_provider.dart';
import 'package:simpul_api/simpul_api.dart';

import '../record/record_robot.dart';
import '../record/server_fixture.dart';
import '../support/fake_auth_repository.dart';
import '../support/fake_money_repository.dart';
import '../support/money_fixtures.dart';
import '../support/pump_app.dart';

final _now = DateTime.now().toUtc().toIso8601String();

JournalDetail _detail(
  String type,
  List<Map<String, Object?>> postings, {
  String? note = 'Kopi',
  String? reversedAt,
}) => standardSerializers.deserializeWith(
  JournalDetail.serializer,
  journalDetailJson(
    'j1',
    type,
    postings,
    at: _now,
    note: note,
    reversedAt: reversedAt,
  ),
)!;

final _expense = _detail('EXPENSE', [postingJson('a1', 'e1', -25000)]);

/// The server's one expense row, opened from Activity.
Future<FakeMoneyRepository> _open(
  WidgetTester tester, [
  JournalDetail? detail,
]) async {
  final (money, _) = await signedIn(
    tester,
    activity: [
      ActivityRecord(
        kind: ActivityKind.expense,
        from: (
          place: (walletId: 'a1', pocket: null, budget: 'e1'),
          account: 'Jago · Utama',
          budget: 'Makan',
          budgeted: true,
        ),
        amountMinor: 25000,
        currency: 'IDR',
        occurredAt: DateTime.now(),
        note: 'Kopi',
        journalId: 'j1',
      ),
    ],
  );
  money.journals['j1'] = detail ?? _expense;
  await tapId(tester, SemanticsIds.navActivityTab);
  await tapId(tester, '${SemanticsIds.activityJournalItem}.j1');
  return money;
}

Future<void> _fill(WidgetTester tester, String id, String text) async {
  await tester.enterText(
    find.descendant(of: byId(id), matching: find.byType(TextField)),
    text,
  );
  await tester.pump();
}

void main() {
  testWidgets('a row opens the journal with what it holds', (tester) async {
    await _open(tester);

    expect(find.text('Kopi'), findsWidgets);
    expect(find.text('Jago · Utama'), findsOneWidget);
    expect(find.text('Makan'), findsOneWidget);
    expect(find.text('-Rp 25.000'), findsOneWidget);
  });

  testWidgets('voiding asks first, then voids once and goes back', (
    tester,
  ) async {
    final money = await _open(tester);

    await tapId(tester, SemanticsIds.journalVoidButton);
    await tapId(tester, SemanticsIds.journalVoidCancelButton);
    expect(money.calls, isEmpty);

    await tapId(tester, SemanticsIds.journalVoidButton);
    await tapId(tester, SemanticsIds.journalVoidConfirmButton);

    expect(money.calls.single.method, 'reverse');
    expect(money.calls.single.args['id'], 'j1');
    expect(byId(SemanticsIds.journalVoidButton), findsNothing);
    expect(byId(SemanticsIds.navActivityTab), findsOneWidget);
  });

  testWidgets('a void the server refuses stays and says why', (tester) async {
    final money = await _open(tester);
    money.journalError = problemError(409, 'ALREADY_REVERSED');

    await tapId(tester, SemanticsIds.journalVoidButton);
    await tapId(tester, SemanticsIds.journalVoidConfirmButton);

    expect(
      errorText(tester),
      'Transaksi ini sudah dibatalkan atau tidak bisa dibatalkan.',
    );
    expect(byId(SemanticsIds.journalVoidButton), findsOneWidget);
  });

  testWidgets('a new amount amends the same account and Budget', (
    tester,
  ) async {
    final money = await _open(tester);

    await tapId(tester, SemanticsIds.journalAmountButton);
    await _fill(tester, SemanticsIds.journalAmountInput, '30000');
    await tapId(tester, SemanticsIds.journalDialogSaveButton);

    final call = money.calls.single;
    expect(call.method, 'amend');
    expect(call.args, {
      'id': 'j1',
      'income': false,
      'accountId': 'a1',
      'budgetId': 'e1',
      'amountMinor': 30000,
      'note': 'Kopi',
    });
    expect(byId(SemanticsIds.navActivityTab), findsOneWidget);
  });

  testWidgets('an empty or zero amount sends nothing', (tester) async {
    final money = await _open(tester);

    await tapId(tester, SemanticsIds.journalAmountButton);
    for (final text in ['', '0']) {
      await _fill(tester, SemanticsIds.journalAmountInput, text);
      await tapId(tester, SemanticsIds.journalDialogSaveButton);
      expect(byId(SemanticsIds.journalAmountInput), findsOneWidget);
    }

    expect(money.calls, isEmpty);
  });

  testWidgets('an expense from Dana Bebas amends with no Budget', (
    tester,
  ) async {
    final money = await _open(
      tester,
      _detail('EXPENSE', [postingJson('a1', 'ff', -25000)]),
    );

    await tapId(tester, SemanticsIds.journalAmountButton);
    await _fill(tester, SemanticsIds.journalAmountInput, '30000');
    await tapId(tester, SemanticsIds.journalDialogSaveButton);

    expect(money.calls.single.args['budgetId'], isNull);
  });

  testWidgets('an income amends as an income', (tester) async {
    final money = await _open(
      tester,
      _detail('INCOME', [postingJson('a1', 'ff', 25000)]),
    );

    await tapId(tester, SemanticsIds.journalAmountButton);
    await _fill(tester, SemanticsIds.journalAmountInput, '30000');
    await tapId(tester, SemanticsIds.journalDialogSaveButton);

    expect(money.calls.single.args['income'], isTrue);
    expect(money.calls.single.args['budgetId'], isNull);
  });

  testWidgets('the note is saved in place', (tester) async {
    final money = await _open(tester);

    await tapId(tester, SemanticsIds.journalNoteButton);
    await _fill(tester, SemanticsIds.journalNoteInput, 'Es kopi');
    await tapId(tester, SemanticsIds.journalDialogSaveButton);

    expect(money.notes, [('j1', 'Es kopi')]);
    expect(money.calls, isEmpty);
    expect(byId(SemanticsIds.journalVoidButton), findsOneWidget);
  });

  testWidgets('a voided journal offers no changes', (tester) async {
    await _open(
      tester,
      _detail('EXPENSE', [
        postingJson('a1', 'e1', -25000),
      ], reversedAt: '2026-12-15T11:00:00Z'),
    );

    expect(find.text('Transaksi ini sudah dibatalkan.'), findsOneWidget);
    expect(byId(SemanticsIds.journalVoidButton), findsNothing);
    expect(byId(SemanticsIds.journalAmountButton), findsNothing);
    expect(byId(SemanticsIds.journalNoteButton), findsNothing);
  });

  testWidgets('a transfer can be voided or noted, not given a new amount', (
    tester,
  ) async {
    await _open(
      tester,
      _detail('ENVELOPE_TRANSFER', [
        postingJson('a1', 'e1', -1000),
        postingJson('a1', 'ff', 1000),
      ]),
    );

    expect(byId(SemanticsIds.journalVoidButton), findsOneWidget);
    expect(byId(SemanticsIds.journalNoteButton), findsOneWidget);
    expect(byId(SemanticsIds.journalAmountButton), findsNothing);
  });

  testWidgets('a failed load offers a retry', (tester) async {
    final (money, _) = await signedIn(
      tester,
      activity: [
        ActivityRecord(
          kind: ActivityKind.expense,
          from: (
            place: (walletId: 'a1', pocket: null, budget: 'e1'),
            account: 'Jago · Utama',
            budget: 'Makan',
            budgeted: true,
          ),
          amountMinor: 25000,
          currency: 'IDR',
          occurredAt: DateTime.now(),
          journalId: 'j1',
        ),
      ],
    );
    money.journals['j1'] = _expense;
    money.detailError = DioException(requestOptions: RequestOptions());
    await tapId(tester, SemanticsIds.navActivityTab);
    await tapId(tester, '${SemanticsIds.activityJournalItem}.j1');
    expect(find.text('Gagal terhubung ke server. Coba lagi.'), findsOneWidget);

    money.detailError = null;
    await tapId(tester, SemanticsIds.journalRetryButton);

    expect(byId(SemanticsIds.journalVoidButton), findsOneWidget);
  });
}
