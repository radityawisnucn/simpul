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
    await type(tester, '10 000');
    await tapId(tester, SemanticsIds.addSaveButton);
    await tapId(tester, SemanticsIds.navActivityTab);

    expect(
      tester.getTopLeft(find.text('Dana Bebas').first).dy,
      lessThan(tester.getTopLeft(find.text('Kopi')).dy),
    );
  });

  testWidgets('Home keeps the last three and leads to the rest', (
    tester,
  ) async {
    await _app(tester);
    await tapId(tester, SemanticsIds.navAddButton);
    await type(tester, '10 000');
    await tapId(tester, SemanticsIds.addSaveButton);

    expect(find.text('Makan siang'), findsNothing);
    await tapId(tester, SemanticsIds.homeAllTransactionsButton);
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
}
