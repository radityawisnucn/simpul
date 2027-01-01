import 'package:dio/dio.dart';
import 'package:flutter/widgets.dart' show Locale;
import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/core/semantics_ids.dart';
import 'package:simpul/features/activity/presentation/session_transactions.dart';
import 'package:simpul/features/activity/presentation/spending_chart.dart';
import 'package:simpul/features/report/domain/category_report.dart';
import 'package:simpul/l10n/gen/app_localizations.dart';
import 'package:simpul_api/simpul_api.dart';

import '../record/record_robot.dart';
import '../record/server_fixture.dart';
import '../support/fake_money_repository.dart';
import '../support/money_fixtures.dart';
import '../support/pump_app.dart';

final _now = DateTime.now();

/// (note, spent, account), all of today.
List<JournalListItem> _items(List<(String, int, String)> rows) =>
    standardSerializers
        .deserializeWith(
          JournalList.serializer,
          journalListJson([
            for (final (note, spent, account) in rows)
              journalItemJson(
                note,
                'EXPENSE',
                [postingJson(account, 'e1', -spent)],
                at: _now.toUtc().toIso8601String(),
                note: note,
              ),
          ]),
        )!
        .items
        .toList();

const _report = CategoryReport(
  currency: 'IDR',
  items: [
    (code: 'food_drinks', spentMinor: 300000),
    (code: null, spentMinor: 100000),
    (code: 'housing', spentMinor: 90000),
    (code: 'transport', spentMinor: 80000),
    (code: 'health', spentMinor: 20000),
    (code: 'education', spentMinor: 10000),
  ],
);

String _slice(int i) => '${SemanticsIds.activitySliceItem}.$i';

Future<FakeMoneyRepository> _activity(
  WidgetTester tester,
  List<(String, int, String)> rows,
) async {
  final (money, _) = await signedIn(tester);
  money
    ..categorySpending = _report
    ..spanJournals = _items(rows);
  await tapId(tester, SemanticsIds.navActivityTab);
  // It opens on the card of Home.
  await pickId(
    tester,
    SemanticsIds.activityAccountButton,
    '${SemanticsIds.activityAccountItem}.all',
  );
  return money;
}

void main() {
  testWidgets('a category opens its transactions of the month', (tester) async {
    final money = await _activity(tester, [
      ('Kopi', 25000, 'a1'),
      ('Bakso', 275000, 'p1'),
    ]);
    await tapId(tester, _slice(0));

    expect(money.spentOnAsked, [(null, 'food_drinks')]);
    final (from, to) = money.spanAsked.last;
    expect((from.month, from.day), (_now.month, 1));
    expect(to, DateTime(_now.year, _now.month + 1, 0));
    // The figure of the chart, and each row with its Wallet.
    expect(textIn(SemanticsIds.categoryTotalText, 'Rp 300.000'), findsOne);
    expect(find.text('Jago · Utama · Makan'), findsOne);
    expect(find.text('BCA · Harian · Makan'), findsOne);

    await tapId(tester, SemanticsIds.categoryCloseButton);
    expect(byId(SemanticsIds.categoryTotalText), findsNothing);
  });

  testWidgets('spending without a category can be opened too', (tester) async {
    final money = await _activity(tester, [('Parkir', 100000, 'a1')]);
    await tapId(tester, _slice(1));
    expect(money.spentOnAsked, [(null, 'none')]);
    expect(textIn(SemanticsIds.categoryTotalText, 'Rp 100.000'), findsOne);
  });

  testWidgets('Other lists its categories, each with a sheet of its own', (
    tester,
  ) async {
    final money = await _activity(tester, [('Obat', 20000, 'a1')]);
    await tapId(tester, _slice(4));
    expect(money.spentOnAsked, [(null, 'health,education')]);
    expect(textIn(SemanticsIds.categoryTotalText, 'Rp 30.000'), findsOne);

    await tapId(tester, '${SemanticsIds.categoryPartItem}.health');
    expect(money.spentOnAsked.last, (null, 'health'));
    expect(textIn(SemanticsIds.categoryTotalText, 'Rp 20.000'), findsOne);
  });

  testWidgets('the sheet is of the account the chart is on', (tester) async {
    final money = await _activity(tester, [('Kopi', 25000, 'a1')]);
    money.accountSpending = {
      'a1': const CategoryReport(
        currency: 'IDR',
        items: [(code: 'food_drinks', spentMinor: 25000)],
      ),
    };
    await tapId(tester, SemanticsIds.activityAccountButton);
    await tapId(tester, '${SemanticsIds.activityAccountItem}.a1');
    await tapId(tester, _slice(0));
    expect(money.spentOnAsked, [('a1', 'food_drinks')]);
    expect(textIn(SemanticsIds.categoryTotalText, 'Rp 25.000'), findsOne);
  });

  testWidgets('a row the app cannot place is counted, not dropped', (
    tester,
  ) async {
    await _activity(tester, [('Kopi', 25000, 'a1'), ('Lama', 275000, 'gone')]);
    await tapId(tester, _slice(0));
    expect(byId(SemanticsIds.categoryHiddenText), findsOne);
  });

  testWidgets('a list that fails can be retried', (tester) async {
    final money = await _activity(tester, [('Kopi', 300000, 'a1')]);
    money.spanError = DioException(requestOptions: RequestOptions());
    await tapId(tester, _slice(0));
    expect(find.text('Kopi'), findsNothing);
    money.spanError = null;
    await tapId(tester, SemanticsIds.categoryRetryButton);
    expect(find.text('Kopi'), findsOne);
  });

  testWidgets('a row opens its journal over the sheet', (tester) async {
    await _activity(tester, [('Kopi', 300000, 'a1')]);
    await tapId(tester, _slice(0));
    await tapId(tester, '${SemanticsIds.activityJournalItem}.Kopi');
    expect(byId(SemanticsIds.journalBackButton), findsOne);
  });

  test('a transfer is told by where it went, an allocation as one', () {
    final l10n = lookupAppLocalizations(const Locale('id'));
    ActivitySide side(String account, String? budget) => (
      account: account,
      budget: budget,
      budgeted: true,
      place: (walletId: 'a1', pocket: null, budget: budget),
    );
    String place(ActivityKind kind, ActivitySide from, ActivitySide to) =>
        transferPlace(
          l10n,
          ActivityRecord(
            kind: kind,
            from: from,
            to: to,
            amountMinor: 1,
            currency: 'IDR',
            occurredAt: _now,
          ),
        );
    final jago = side('Jago', null);
    expect(
      place(ActivityKind.transferAccounts, jago, side('BCA', null)),
      'BCA',
    );
    expect(
      place(ActivityKind.transferBudgets, jago, side('Jago', 'Makan')),
      'Makan',
    );
    // Many Budgets, of which the record names the first.
    expect(
      place(ActivityKind.allocation, jago, side('Jago', 'Kos')),
      'Alokasi ke Budget',
    );
  });
}
