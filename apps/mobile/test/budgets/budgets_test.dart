import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/core/semantics_ids.dart';
import 'package:simpul/features/money_view/envelopes.dart';
import 'package:simpul/features/money_view/money_view.dart';
import 'package:simpul/features/money_view/money_view_provider.dart';

import '../record/record_robot.dart';
import '../support/fake_auth_repository.dart';
import '../support/pump_app.dart';

WalletView _wallet(String id, int left) => WalletView(
  id: id,
  institutionCode: id,
  institutionName: id,
  name: 'x',
  currency: 'IDR',
  budgeted: true,
  balanceMinor: left,
  freeFundsMinor: 0,
  budgets: [BudgetView(name: 'Makan', remainingMinor: left, limitMinor: 1000)],
);

void main() {
  test('a Budget sums its cells in every Wallet (BR-26)', () {
    final makan = envelopesOf(
      MoneyView(
        currency: 'IDR',
        budgets: const [],
        freeFundsMinor: 0,
        wallets: [_wallet('a', 700), _wallet('b', -200)],
      ),
    ).single;

    expect(makan.remainingMinor, 500);
    expect(makan.limitMinor, 2000);
    expect(makan.cells.map((c) => c.remainingMinor), [700, -200]);
  });

  testWidgets('from Home to the list, then one Budget', (tester) async {
    await pumpApp(tester, FakeAuthRepository()..restored = fakeSession());
    ProviderScope.containerOf(
      tester.element(find.byType(MaterialApp)),
    ).read(sampleDataProvider.notifier).use();
    await tester.pumpAndSettle();

    await tapId(tester, SemanticsIds.homeAllBudgetsButton);
    expect(
      textIn(SemanticsIds.budgetsTotalText, 'Rp 3.150.000'),
      findsOneWidget,
    );
    expect(find.text('Dana Darurat'), findsOneWidget);

    await tapId(tester, '${SemanticsIds.budgetsItem}.Makan');
    expect(find.text('Rp 620.000'), findsWidgets);
    expect(find.text('Rp 1.180.000'), findsOneWidget);
    expect(find.text('Jago · Harian'), findsOneWidget);
    expect(find.text('Kopi'), findsOneWidget);
    expect(find.text('Gaji'), findsNothing);
  });
}
