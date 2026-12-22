import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/core/semantics_ids.dart';
import 'package:simpul/features/home/presentation/home_blocks.dart';
import 'package:simpul/features/money/data/money_repository.dart';
import 'package:simpul_api/simpul_api.dart';

import '../record/record_robot.dart';
import '../record/server_fixture.dart';
import '../support/money_fixtures.dart';
import '../support/pump_app.dart';
import '../support/fake_auth_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/material.dart';
import 'package:simpul/features/money_view/money_view_provider.dart';

final _now = DateTime.now().toUtc().toIso8601String();

/// Rows are (note, spent, balance after); newest first, as the server sends.
HistoryPage _page(List<(String, int, int)> rows, {String? next}) => (
  items: standardSerializers
      .deserializeWith(
        JournalList.serializer,
        journalListJson([
          for (final (note, spent, balance) in rows)
            journalItemJson(
              note,
              'EXPENSE',
              [postingJson('a1', 'e1', -spent)],
              at: _now,
              note: note,
              balance: balance,
            ),
        ]),
      )!
      .items
      .toList(),
  nextCursor: next,
);

ActivityRecord _record(String note) => ActivityRecord(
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
  note: note,
);

Future<void> _openAll(WidgetTester tester) =>
    tapId(tester, SemanticsIds.navActivityTab);

Future<void> _openJago(WidgetTester tester) async {
  await tapId(tester, SemanticsIds.navActivityTab);
  await tapId(tester, '${SemanticsIds.activityAccountItem}.a1');
}

void main() {
  testWidgets('a Wallet shows the balance after each journal', (tester) async {
    final (money, _) = await signedIn(tester);
    money.history = {
      '': _page([('Kopi', 25000, 475000), ('Bakso', 15000, 500000)]),
    };
    await _openJago(tester);

    expect(money.historyAsked, [('a1', null)]);
    expect(find.text('Kopi'), findsOneWidget);
    expect(find.text('Saldo Rp 475.000'), findsOneWidget);
    expect(find.text('Saldo Rp 500.000'), findsOneWidget);
  });

  testWidgets('more loads the next page after the first', (tester) async {
    final (money, _) = await signedIn(tester);
    money.history = {
      '': _page([('Kopi', 25000, 475000)], next: 'c2'),
      'c2': _page([('Bakso', 15000, 500000)]),
    };
    await _openJago(tester);
    expect(find.text('Bakso'), findsNothing);

    await tapId(tester, SemanticsIds.activityMoreButton);

    expect(money.historyAsked.last, ('a1', 'c2'));
    expect(find.text('Kopi'), findsOneWidget);
    expect(find.text('Bakso'), findsOneWidget);
    expect(byId(SemanticsIds.activityMoreButton), findsNothing);
  });

  testWidgets('a failed next page keeps the rows and can be tried again', (
    tester,
  ) async {
    final (money, _) = await signedIn(tester);
    money.history = {
      '': _page([('Kopi', 25000, 475000)], next: 'c2'),
      'c2': _page([('Bakso', 15000, 500000)]),
    };
    await _openJago(tester);
    money.historyError = DioException(requestOptions: RequestOptions());
    await tapId(tester, SemanticsIds.activityMoreButton);

    expect(find.text('Kopi'), findsOneWidget);
    expect(find.text('Gagal terhubung ke server. Coba lagi.'), findsOneWidget);

    money.historyError = null;
    await tapId(tester, SemanticsIds.activityMoreButton);

    expect(find.text('Bakso'), findsOneWidget);
    expect(find.text('Gagal terhubung ke server. Coba lagi.'), findsNothing);
  });

  testWidgets('a reload of the money refetches the history once', (
    tester,
  ) async {
    final (money, container) = await signedIn(tester);
    await _openJago(tester);
    expect(money.historyAsked, hasLength(1));

    // What a recorded journal does: new figures from the server.
    money.view = money.view.copyWith(freeFundsMinor: 1);
    container.invalidate(serverMoneyProvider);
    await tester.pumpAndSettle();

    expect(money.historyAsked, hasLength(2));
  });

  testWidgets('a failure says so and retry loads again', (tester) async {
    final (money, _) = await signedIn(tester);
    money.historyError = DioException(requestOptions: RequestOptions());
    await _openJago(tester);
    expect(find.text('Gagal terhubung ke server. Coba lagi.'), findsOneWidget);

    money
      ..historyError = null
      ..history = {
        '': _page([('Kopi', 25000, 475000)]),
      };
    await tapId(tester, SemanticsIds.activityRetryButton);

    expect(find.text('Kopi'), findsOneWidget);
    expect(find.text('Gagal terhubung ke server. Coba lagi.'), findsNothing);
  });

  testWidgets('a Wallet with no journals says so', (tester) async {
    await signedIn(tester);
    await _openJago(tester);

    expect(find.text('Belum ada transaksi.'), findsOneWidget);
  });

  testWidgets('All goes back to every Wallet', (tester) async {
    final (money, _) = await signedIn(tester);
    money.history = {
      '': _page([('Kopi', 25000, 475000)]),
    };
    await _openJago(tester);
    await tapId(tester, '${SemanticsIds.activityAccountItem}.all');

    expect(find.text('Saldo Rp 475.000'), findsNothing);
    expect(find.text('Belum ada transaksi.'), findsOneWidget);
  });

  testWidgets('the sample has no Wallet filter', (tester) async {
    await pumpApp(tester, FakeAuthRepository()..restored = fakeSession());
    ProviderScope.containerOf(
      tester.element(find.byType(MaterialApp)),
    ).read(sampleDataProvider.notifier).use();
    await tester.pumpAndSettle();
    await tapId(tester, SemanticsIds.navActivityTab);

    expect(byId('${SemanticsIds.activityAccountItem}.all'), findsNothing);
  });

  testWidgets('Activity loads older journals, and a failure keeps the rows', (
    tester,
  ) async {
    final (money, _) = await signedIn(
      tester,
      activity: [_record('Kopi')],
      view: serverView.copyWith(activityCursor: 'c2'),
    );
    money.history = {
      'c2': _page([('Bakso', 15000, 500000)]),
    };
    await _openAll(tester);
    expect(find.text('Bakso'), findsNothing);
    money.historyError = DioException(requestOptions: RequestOptions());
    await tapId(tester, SemanticsIds.activityMoreButton);

    expect(find.text('Kopi'), findsOneWidget);
    expect(find.text('Gagal terhubung ke server. Coba lagi.'), findsOneWidget);

    money.historyError = null;
    await tapId(tester, SemanticsIds.activityMoreButton);

    expect(money.historyAsked, [(null, 'c2'), (null, 'c2')]);
    expect(find.text('Kopi'), findsOneWidget);
    expect(find.text('Bakso'), findsOneWidget);
    expect(byId(SemanticsIds.activityMoreButton), findsNothing);
  });

  testWidgets('Activity offers no more on the last page', (tester) async {
    await signedIn(tester, activity: [_record('Kopi')]);
    await _openAll(tester);

    expect(find.text('Kopi'), findsOneWidget);
    expect(byId(SemanticsIds.activityMoreButton), findsNothing);
  });

  testWidgets('Activity starts over when the money reloads', (tester) async {
    final (money, container) = await signedIn(
      tester,
      activity: [_record('Kopi')],
      view: serverView.copyWith(activityCursor: 'c2'),
    );
    money.history = {
      'c2': _page([('Bakso', 15000, 500000)]),
    };
    await _openAll(tester);
    await tapId(tester, SemanticsIds.activityMoreButton);
    expect(find.text('Bakso'), findsOneWidget);

    money.view = money.view.copyWith(freeFundsMinor: 1);
    container.invalidate(serverMoneyProvider);
    await tester.pumpAndSettle();

    expect(find.text('Bakso'), findsNothing);
    expect(byId(SemanticsIds.activityMoreButton), findsOneWidget);
  });

  testWidgets('every journal type is a row and the balance adds up', (
    tester,
  ) async {
    final (money, _) = await signedIn(tester);
    // Newest first, with the balance of Jago after each.
    money.history = {
      '': (
        items: standardSerializers
            .deserializeWith(
              JournalList.serializer,
              journalListJson([
                journalItemJson(
                  'j6',
                  'INCOME',
                  [postingJson('a1', 'ff', 100000)],
                  at: _now,
                  balance: 1095000,
                ),
                journalItemJson(
                  'j5',
                  'ADJUSTMENT',
                  [postingJson('a1', 'ff', -5000)],
                  at: _now,
                  balance: 995000,
                ),
                journalItemJson(
                  'j4',
                  'REVERSAL',
                  [postingJson('a1', 'e1', 20000)],
                  at: _now,
                  reversalOf: 'j3',
                  balance: 1000000,
                ),
                journalItemJson(
                  'j3',
                  'EXPENSE',
                  [postingJson('a1', 'e1', -20000)],
                  at: _now,
                  reversedAt: _now,
                  balance: 980000,
                ),
                journalItemJson(
                  'j2',
                  'ALLOCATION',
                  [
                    postingJson('a1', 'ff', -300000),
                    postingJson('a1', 'e1', 300000),
                  ],
                  at: _now,
                  balance: 1000000,
                ),
                journalItemJson(
                  'j1',
                  'OPENING_BALANCE',
                  [postingJson('a1', 'ff', 1000000)],
                  at: _now,
                  balance: 1000000,
                ),
              ]),
            )!
            .items
            .toList(),
        nextCursor: null,
      ),
    };
    await _openJago(tester);

    final rows = [
      for (final c in tester.widgetList<TransactionCard>(
        find.byType(TransactionCard),
      ))
        ...c.transactions,
    ];
    expect(rows, hasLength(6));
    expect(find.text('Saldo awal'), findsOneWidget);
    expect(find.text('Alokasi ke Budget'), findsOneWidget);
    expect(find.text('Pembatalan'), findsOneWidget);
    expect(find.text('Penyesuaian saldo'), findsOneWidget);
    for (var i = 0; i < rows.length - 1; i++) {
      // A move between Budgets of one Wallet leaves the balance as it is.
      final moved = rows[i].transfer ? 0 : rows[i].amountMinor;
      expect(rows[i].balanceMinor! - rows[i + 1].balanceMinor!, moved);
    }
    expect(find.textContaining('Dibatalkan'), findsOneWidget);
  });
}
