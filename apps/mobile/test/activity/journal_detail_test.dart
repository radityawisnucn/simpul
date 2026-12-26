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
  String? category,
}) => standardSerializers.deserializeWith(
  JournalDetail.serializer,
  journalDetailJson(
    'j1',
    type,
    postings,
    at: _now,
    note: note,
    reversedAt: reversedAt,
    category: category,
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
    catalog: const [
      (id: 'c1', code: 'food_drinks', income: false),
      (id: 'c2', code: 'groceries', income: false),
      (id: 'c3', code: 'salary', income: true),
    ],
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
    expect(find.text('-Rp 25.000'), findsWidgets);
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

  testWidgets('it is a sheet that opens locked and unlocks in place', (
    tester,
  ) async {
    await _open(
      tester,
      _detail('EXPENSE', [postingJson('a1', 'e1', -25000)], category: 'c1'),
    );
    expect(find.byType(BottomSheet), findsOneWidget);
    expect(find.text('Makan & minum'), findsOneWidget);
    expect(byId(SemanticsIds.journalNoteInput), findsNothing);
    // Locked, a row does nothing.
    await tapId(tester, SemanticsIds.journalEditFromBudgetButton);
    expect(byId('${SemanticsIds.addBudgetOption}.free'), findsNothing);

    double gap(String a, String b) =>
        tester.getTopLeft(byId(b)).dy - tester.getTopLeft(byId(a)).dy;
    const rows = (
      SemanticsIds.journalEditAmountText,
      SemanticsIds.journalEditDateButton,
    );
    final before = gap(rows.$1, rows.$2);
    await tapId(tester, SemanticsIds.journalEditButton);
    expect(gap(rows.$1, rows.$2), before);
    expect(byId(SemanticsIds.journalNoteInput), findsOneWidget);
    expect(byId(SemanticsIds.journalVoidButton), findsNothing);
    expect(find.byType(Dialog), findsNothing);
  });

  testWidgets('the note and the category are saved without a correction', (
    tester,
  ) async {
    final money = await _open(tester);

    await tapId(tester, SemanticsIds.journalEditButton);
    await _fill(tester, SemanticsIds.journalNoteInput, 'Es kopi');
    await tapId(tester, SemanticsIds.journalEditCategoryButton);
    // Only the categories of its kind.
    expect(byId('${SemanticsIds.addCategoryOption}.salary'), findsNothing);
    await tapId(tester, '${SemanticsIds.addCategoryOption}.groceries');
    await tapId(tester, SemanticsIds.journalEditSaveButton);

    expect(money.updates, [(id: 'j1', note: 'Es kopi', categoryId: 'c2')]);
    expect(money.calls, isEmpty);
    // Locked again, on the same journal.
    expect(byId(SemanticsIds.journalEditButton), findsOneWidget);
    expect(find.text('Es kopi'), findsWidgets);
    expect(byId(SemanticsIds.journalVoidButton), findsOneWidget);
  });

  testWidgets('a tick without changes only locks', (tester) async {
    final money = await _open(tester);
    await tapId(tester, SemanticsIds.journalEditButton);
    await tapId(tester, SemanticsIds.journalEditSaveButton);
    expect(money.updates, isEmpty);
    expect(money.calls, isEmpty);
    expect(byId(SemanticsIds.journalEditButton), findsOneWidget);
  });

  testWidgets('a note the server refuses stays typed and says why', (
    tester,
  ) async {
    final money = await _open(tester);
    await tapId(tester, SemanticsIds.journalEditButton);
    await _fill(tester, SemanticsIds.journalNoteInput, 'Es kopi');
    money.journalError = problemError(503, 'UNAVAILABLE');
    await tapId(tester, SemanticsIds.journalEditSaveButton);
    expect(errorText(tester), 'Gagal terhubung ke server. Coba lagi.');
    expect(find.text('Es kopi'), findsOneWidget);
    expect(byId(SemanticsIds.journalEditSaveButton), findsOneWidget);
  });

  testWidgets('voiding is asked for at the bottom of the sheet', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await _open(tester);
    final sheet = tester.getRect(find.byType(BottomSheet));
    final button = tester.getRect(byId(SemanticsIds.journalVoidButton));
    expect(sheet.bottom - button.bottom, lessThan(40));
    await tapId(tester, SemanticsIds.journalVoidButton);
    expect(find.byType(Dialog), findsNothing);
    // It asks where it was, and nothing moves.
    expect(tester.getRect(find.byType(BottomSheet)), sheet);
    expect(
      tester.getRect(byId(SemanticsIds.journalVoidConfirmButton)).bottom,
      closeTo(button.bottom, 1),
    );
  });

  testWidgets('the sheet fits a small phone with large text', (tester) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 1.6;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    await _open(tester);
    await tapId(tester, SemanticsIds.journalVoidButton);
    await tapId(tester, SemanticsIds.journalVoidCancelButton);
    await tapId(tester, SemanticsIds.journalEditButton);
    await tapId(tester, SemanticsIds.journalEditDateButton);
    expect(tester.takeException(), isNull);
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
    expect(byId(SemanticsIds.journalEditButton), findsNothing);
  });

  testWidgets('a transfer can be edited or voided', (tester) async {
    await _open(
      tester,
      _detail('ENVELOPE_TRANSFER', [
        postingJson('a1', 'e1', -1000),
        postingJson('a1', 'ff', 1000),
      ]),
    );

    expect(byId(SemanticsIds.journalVoidButton), findsOneWidget);
    expect(byId(SemanticsIds.journalEditButton), findsOneWidget);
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
