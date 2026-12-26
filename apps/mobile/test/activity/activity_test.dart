import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/core/semantics_ids.dart';
import 'package:simpul/features/money_view/money_view_provider.dart';

import '../record/record_robot.dart';
import '../record/server_fixture.dart';
import '../support/fake_auth_repository.dart';
import '../support/pump_app.dart';

Future<void> _app(WidgetTester tester, {bool sample = true}) async {
  await pumpApp(tester, FakeAuthRepository()..restored = fakeSession());
  if (!sample) return;
  ProviderScope.containerOf(
    tester.element(find.byType(MaterialApp)),
  ).read(sampleDataProvider.notifier).use();
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('history is grouped by day with what was spent', (tester) async {
    await _app(tester);
    await tapId(tester, SemanticsIds.navActivityTab);

    expect(find.text('Hari ini'), findsOneWidget);
    expect(find.text('Kemarin'), findsOneWidget);
    expect(find.text('Makan siang'), findsOneWidget);
    // Income minus spending of the day.
    expect(find.text('+Rp 7.475.000'), findsOneWidget);
  });

  testWidgets('what is recorded comes first', (tester) async {
    await _app(tester);
    await tapId(tester, SemanticsIds.navAddButton);
    await tapId(tester, SemanticsIds.addMenuManualItem);
    await type(tester, '10 000');
    await tapId(tester, SemanticsIds.addSaveButton);
    await tapId(tester, SemanticsIds.navActivityTab);

    expect(
      tester.getTopLeft(find.text('Dana Bebas').first).dy,
      lessThan(tester.getTopLeft(find.text('Kopi')).dy),
    );
  });

  testWidgets('Home leads to the whole history', (tester) async {
    await _app(tester);
    await tapId(tester, SemanticsIds.navAddButton);
    await tapId(tester, SemanticsIds.addMenuManualItem);
    await type(tester, '10 000');
    await tapId(tester, SemanticsIds.addSaveButton);

    await tapId(tester, SemanticsIds.homeAllTransactionsButton);
    // Days are named only there.
    expect(find.text('Kemarin'), findsOneWidget);
    expect(find.text('Makan siang'), findsOneWidget);
  });

  testWidgets('nothing recorded says so', (tester) async {
    await _app(tester, sample: false);
    await tapId(tester, SemanticsIds.navActivityTab);

    expect(find.text('Belum ada transaksi.'), findsOneWidget);
  });

  testWidgets('server mode lists the journals of the server', (tester) async {
    await signedIn(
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
        ),
      ],
    );
    await tapId(tester, SemanticsIds.navActivityTab);

    expect(find.text('Kopi'), findsOneWidget);
    expect(find.text('Jago · Utama · Makan'), findsOneWidget);
    expect(find.text('-Rp 25.000'), findsWidgets);
  });

  testWidgets('a server user with no journals sees the empty line', (
    tester,
  ) async {
    await signedIn(tester);
    await tapId(tester, SemanticsIds.navActivityTab);

    expect(find.text('Belum ada transaksi.'), findsOneWidget);
  });

  testWidgets('a day total counts live income and spending only', (
    tester,
  ) async {
    ActivitySide side(String? budget) => (
      place: (walletId: 'a1', pocket: null, budget: budget),
      account: 'Jago · Utama',
      budget: budget == null ? null : 'Makan',
      budgeted: true,
    );
    ActivityRecord rec(
      ActivityKind kind,
      int amount, {
      bool from = false,
      bool voided = false,
    }) => ActivityRecord(
      kind: kind,
      from: from ? side('e1') : null,
      to: from ? null : side(null),
      amountMinor: amount,
      currency: 'IDR',
      occurredAt: DateTime.now(),
      voided: voided,
    );
    await signedIn(
      tester,
      // Oldest first.
      activity: [
        rec(ActivityKind.openingBalance, 9000000),
        rec(ActivityKind.adjustment, 4000),
        rec(ActivityKind.expense, 20000, from: true, voided: true),
        rec(ActivityKind.reversal, 20000),
        rec(ActivityKind.income, 100000),
        rec(ActivityKind.expense, 30000, from: true),
      ],
    );
    await tapId(tester, SemanticsIds.navActivityTab);

    expect(find.text('+Rp 70.000'), findsOneWidget);
  });
}
