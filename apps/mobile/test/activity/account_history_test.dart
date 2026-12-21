import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/core/semantics_ids.dart';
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

  testWidgets('a page of hidden rows offers more, not an empty line', (
    tester,
  ) async {
    final (money, _) = await signedIn(tester);
    money.history = {
      '': (
        items: standardSerializers
            .deserializeWith(
              JournalList.serializer,
              journalListJson([
                journalItemJson('j1', 'ALLOCATION', [
                  postingJson('a1', 'e1', 100000),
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
    await tapId(tester, SemanticsIds.activityMoreButton);
    expect(find.text('Kopi'), findsOneWidget);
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
}
