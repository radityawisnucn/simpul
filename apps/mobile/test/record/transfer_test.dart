import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/core/semantics_ids.dart';
import 'package:simpul/features/money_view/money_view_provider.dart';

import '../support/fake_auth_repository.dart';
import '../support/pump_app.dart';
import 'record_robot.dart';

Future<ProviderContainer> _transfer(WidgetTester tester) async {
  await pumpApp(tester, FakeAuthRepository()..restored = fakeSession());
  final container = ProviderScope.containerOf(
    tester.element(find.byType(MaterialApp)),
  );
  container.read(sampleDataProvider.notifier).use();
  await tester.pumpAndSettle();
  await tapId(tester, SemanticsIds.navAddButton);
  await tapId(tester, SemanticsIds.addMenuManualItem);
  await tapId(tester, SemanticsIds.addKindButton);
  await tapId(tester, '${SemanticsIds.addKindItem}.transfer');
  return container;
}

void main() {
  testWidgets('moving to another Wallet is reviewed, then saved', (
    tester,
  ) async {
    final container = await _transfer(tester);
    await tapId(tester, SemanticsIds.transferToAccountButton);
    await tapId(tester, '${SemanticsIds.addAccountOption}.s2');
    await type(tester, '100 000');
    await tapId(tester, SemanticsIds.transferReviewButton);

    // Nothing moves before the confirmation.
    expect(container.read(journalProvider), isEmpty);
    expect(find.text('Rp 310.000 sesudah'), findsOneWidget);
    expect(find.text('Rp 2.140.000 sesudah'), findsOneWidget);
    await tapId(tester, SemanticsIds.transferConfirmButton);

    final view = container.read(moneyViewProvider);
    expect(view.totalMinor, 9662500);
    expect(view.wallets[1].balanceMinor, 2450000);
    expect(view.spentMinor, 5230000);
  });

  testWidgets('moving into a Budget of the same Pocket', (tester) async {
    final container = await _transfer(tester);
    await tapId(tester, SemanticsIds.transferToAccountButton);
    await tapId(tester, '${SemanticsIds.addAccountOption}.s1.Harian');
    // The same Dana Bebas on both sides moves nothing.
    expect(
      textIn(SemanticsIds.addWarningText, 'Asal dan tujuan sama.'),
      findsNothing,
    );
    await type(tester, '50 000');
    expect(
      textIn(SemanticsIds.addWarningText, 'Asal dan tujuan sama.'),
      findsOneWidget,
    );

    await tapId(tester, SemanticsIds.transferToBudgetButton);
    await tapId(tester, '${SemanticsIds.addBudgetOption}.Makan');
    await tapId(tester, SemanticsIds.transferReviewButton);
    await tapId(tester, SemanticsIds.transferConfirmButton);

    final pocket = container.read(moneyViewProvider).wallets[0].pockets.first;
    expect(pocket.freeFundsMinor, 360000);
    expect(pocket.balanceMinor, 1250000);
    expect(pocket.budgets.first.remainingMinor, 670000);
  });
}
