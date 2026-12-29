import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/core/design/loading.dart';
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
  await tapId(tester, SemanticsIds.activityAccountButton);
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

    // Near the end of the list already: nothing to tap.
    expect(money.historyAsked, [('a1', null), ('a1', 'c2')]);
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
    money.pageErrors['c2'] = DioException(requestOptions: RequestOptions());
    await _openJago(tester);

    expect(find.text('Kopi'), findsOneWidget);
    expect(find.text('Gagal terhubung ke server. Coba lagi.'), findsOneWidget);

    money.pageErrors.clear();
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
    await tapId(tester, SemanticsIds.activityAccountButton);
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
    await tapId(tester, SemanticsIds.activityFilterButton);

    expect(byId('${SemanticsIds.activityKindItem}.all'), findsOneWidget);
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
    money.historyError = DioException(requestOptions: RequestOptions());
    await _openAll(tester);
    expect(find.text('Bakso'), findsNothing);

    expect(find.text('Kopi'), findsOneWidget);
    expect(find.text('Gagal terhubung ke server. Coba lagi.'), findsOneWidget);

    money.historyError = null;
    await tapId(tester, SemanticsIds.activityMoreButton);

    // Without a cursor: Home asking for its seven days.
    expect(money.historyAsked.where((a) => a.$2 != null), [
      (null, 'c2'),
      (null, 'c2'),
    ]);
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

  testWidgets('a reload keeps the rows on screen and shows none twice', (
    tester,
  ) async {
    final (money, container) = await signedIn(
      tester,
      activity: [_record('Kopi')],
      view: serverView.copyWith(activityCursor: 'c2'),
    );
    money.history = {
      'c2': _page([('Bakso', 15000, 500000)]),
    };
    await _openAll(tester);
    expect(find.text('Bakso'), findsOneWidget);

    // Recorded since: what was the first page is now partly the second.
    money
      ..view = money.view.copyWith(freeFundsMinor: 1, activityCursor: 'c3')
      ..history = {
        'c3': _page([('Bakso', 15000, 500000), ('Roti', 5000, 515000)]),
      }
      ..historyGate = Completer<void>();
    container.invalidate(serverMoneyProvider);
    for (var i = 0; i < 4; i++) {
      await tester.pump(const Duration(milliseconds: 16));
    }
    expect(find.text('Bakso'), findsOneWidget, reason: 'while it reloads');
    money.historyGate!.complete();
    await tester.pumpAndSettle();
    expect(find.text('Bakso'), findsOneWidget);
    expect(find.text('Roti'), findsOneWidget);
  });

  testWidgets('scrolling reaches the oldest journal, a page at a time', (
    tester,
  ) async {
    final (money, _) = await signedIn(tester);
    money.history = {
      for (var p = 0; p < 6; p++)
        p == 0 ? '' : 'c$p': _page([
          for (var i = 0; i < 50; i++) ('n${p * 50 + i}', 1000, 1000),
        ], next: p == 5 ? null : 'c${p + 1}'),
    };
    await _openJago(tester);
    expect(money.historyAsked.length, lessThan(6), reason: 'not all at once');

    final list = tester.state<ScrollableState>(
      find
          .descendant(
            of: find.byType(CustomScrollView),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    for (var i = 0; i < 60; i++) {
      final at = list.position.pixels;
      list.position.jumpTo(
        (at + 500).clamp(0, list.position.maxScrollExtent).toDouble(),
      );
      await tester.pump();
      await tester.pump();
      expect(list.position.pixels, greaterThanOrEqualTo(at));
    }
    await tester.pumpAndSettle();
    expect(money.historyAsked.map((a) => a.$2), [
      null,
      'c1',
      'c2',
      'c3',
      'c4',
      'c5',
    ]);
    list.position.jumpTo(list.position.maxScrollExtent);
    await tester.pumpAndSettle();
    expect(find.text('n299'), findsOneWidget);
    expect(find.byType(SkeletonRows), findsNothing);
  });

  testWidgets('every journal type is a row and the balance adds up', (
    tester,
  ) async {
    final (money, _) = await signedIn(tester, view: fxServerView);
    // Oldest first: (id, type, postings, extra); Jago is a1.
    final journals = <(String, String, List<Map<String, Object?>>)>[
      ('j1', 'OPENING_BALANCE', [postingJson('a1', 'ff', 1000000)]),
      (
        'j2',
        'ALLOCATION',
        [postingJson('a1', 'ff', -300000), postingJson('a1', 'e1', 300000)],
      ),
      ('j3', 'EXPENSE', [postingJson('a1', 'e1', -20000)]),
      ('j4', 'REVERSAL', [postingJson('a1', 'e1', 20000)]),
      ('j5', 'ADJUSTMENT', [postingJson('a1', 'ff', -5000)]),
      ('j6', 'INCOME', [postingJson('a1', 'ff', 100000)]),
      (
        'j7',
        'ACCOUNT_TRANSFER',
        [postingJson('a1', 'ff', -50000), postingJson('p1', 'ff', 50000)],
      ),
      (
        'j8',
        'FX_TRANSFER',
        [
          postingJson('a1', 'ff', -81250),
          postingJson('usd1', null, 500, 'USD'),
        ],
      ),
      (
        'j9',
        'ACCOUNT_TRANSFER',
        [postingJson('p1', 'ff', -10000), postingJson('a1', 'ff', 10000)],
      ),
      ('j10', 'EXPENSE', [postingJson('a1', 'e1', -35000)]),
    ];
    // What a1 holds after each, from the postings on a1 alone.
    final deltas = [
      for (final (_, _, ps) in journals)
        ps
            .where((p) => p['accountId'] == 'a1')
            .fold(0, (sum, p) => sum + (p['amountMinor'] as int)),
    ];
    final balances = <int>[];
    for (final d in deltas) {
      balances.add((balances.lastOrNull ?? 0) + d);
    }
    money.history = {
      '': (
        items: standardSerializers
            .deserializeWith(
              JournalList.serializer,
              journalListJson([
                for (var i = journals.length - 1; i >= 0; i--)
                  journalItemJson(
                    journals[i].$1,
                    journals[i].$2,
                    journals[i].$3,
                    at: _now,
                    balance: balances[i],
                    reversedAt: journals[i].$1 == 'j3' ? _now : null,
                    reversalOf: journals[i].$1 == 'j4' ? 'j3' : null,
                    originalAmountMinor: journals[i].$1 == 'j10' ? 30000 : null,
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
    ].reversed.toList(); // oldest first, like journals
    expect(rows, hasLength(journals.length));
    expect(find.text('Saldo awal'), findsOneWidget);
    expect(find.text('Alokasi ke Budget'), findsOneWidget);
    expect(find.text('Pembatalan'), findsOneWidget);
    expect(find.text('Penyesuaian saldo'), findsOneWidget);
    expect(find.textContaining('Dibatalkan'), findsOneWidget);
    expect(find.textContaining('Semula Rp 30.000'), findsOneWidget);
    for (var i = 0; i < rows.length; i++) {
      // The server's balance after the journal, the one on the row.
      expect(rows[i].balanceMinor, balances[i], reason: journals[i].$1);
      final row = rows[i];
      if (!row.transfer) {
        // Income, expense, adjustment, opening and a reversal are signed.
        expect(row.amountMinor, deltas[i], reason: journals[i].$1);
      } else if (deltas[i] != 0) {
        // A transfer shows what moved, unsigned.
        expect(row.amountMinor, deltas[i].abs(), reason: journals[i].$1);
      }
    }
  });

  testWidgets(
    'a journal on an archived account is left out, the next page still comes',
    (tester) async {
      final (money, _) = await signedIn(tester);
      money.history = {
        '': (
          items: standardSerializers
              .deserializeWith(
                JournalList.serializer,
                journalListJson([
                  journalItemJson('j1', 'EXPENSE', [
                    postingJson('gone', 'e1', -100),
                  ], at: _now),
                ]),
              )!
              .items
              .toList(),
          nextCursor: 'c2',
        ),
        'c2': _page([('Kopi', 25000, 475000)]),
      };
      await _openJago(tester);

      expect(find.text('Belum ada transaksi.'), findsNothing);
      expect(find.text('Kopi'), findsOneWidget);
    },
  );

  testWidgets('Activity with a first page of hidden rows goes on to the next', (
    tester,
  ) async {
    final (money, _) = await signedIn(
      tester,
      view: serverView.copyWith(activityCursor: 'c2'),
    );
    money.history = {
      'c2': _page([('Kopi', 25000, 475000)]),
    };
    await _openAll(tester);

    expect(find.text('Belum ada transaksi.'), findsNothing);
    expect(find.text('Kopi'), findsOneWidget);
  });

  testWidgets('a page that arrives after a reload is dropped', (tester) async {
    tallScreen(tester);
    final (money, container) = await signedIn(
      tester,
      activity: [_record('Kopi')],
      view: serverView.copyWith(activityCursor: 'c2'),
    );
    money.history = {
      'c2': _page([('Bakso', 15000, 500000)]),
    };
    money.historyGate = Completer<void>();
    await _openAll(tester);
    // Settling took longer than a skeleton waits (ADR-0057).
    expect(byId(SemanticsIds.loadingSlowText), findsOneWidget);

    money.view = money.view.copyWith(activityCursor: 'c3');
    money.history['c3'] = _page([('Roti', 5000, 515000)]);
    container.invalidate(serverMoneyProvider);
    await tester.pump();
    await tester.pump();
    money.historyGate!.complete();
    await tester.pumpAndSettle();

    expect(find.text('Bakso'), findsNothing);
    expect(find.text('Kopi'), findsOneWidget);
    expect(find.text('Roti'), findsOneWidget);
  });
}
