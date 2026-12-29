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
    await swipeId(tester, SemanticsIds.transferConfirmButton);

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
    await swipeId(tester, SemanticsIds.transferConfirmButton);

    final pocket = container.read(moneyViewProvider).wallets[0].pockets.first;
    expect(pocket.freeFundsMinor, 360000);
    expect(pocket.balanceMinor, 1250000);
    expect(pocket.budgets.first.remainingMinor, 670000);
  });

  testWidgets('half a swipe or a tap sends nothing', (tester) async {
    final container = await _transfer(tester);
    await type(tester, '100 000');
    await tapId(tester, SemanticsIds.transferReviewButton);
    await tapId(tester, SemanticsIds.transferConfirmButton);
    await tester.dragFrom(
      tester.getTopLeft(byId(SemanticsIds.transferConfirmButton)) +
          const Offset(30, 30),
      const Offset(150, 0),
    );
    await tester.pumpAndSettle();

    expect(container.read(journalProvider), isEmpty);
    expect(byId(SemanticsIds.transferConfirmButton), findsOneWidget);
  });

  testWidgets('a screen reader confirms without the drag', (tester) async {
    final container = await _transfer(tester);
    await type(tester, '100 000');
    await tapId(tester, SemanticsIds.transferReviewButton);
    tester.semantics.tap(find.semantics.byLabel('Geser untuk transfer'));
    await tester.pumpAndSettle();

    expect(container.read(journalProvider), hasLength(1));
  });

  testWidgets('swap turns the move around', (tester) async {
    final container = await _transfer(tester);
    await tapId(tester, SemanticsIds.transferToAccountButton);
    await tapId(tester, '${SemanticsIds.addAccountOption}.s2');
    await type(tester, '100 000');
    await tapId(tester, SemanticsIds.transferSwapButton);
    await tapId(tester, SemanticsIds.transferReviewButton);
    await swipeId(tester, SemanticsIds.transferConfirmButton);

    final view = container.read(moneyViewProvider);
    expect(view.wallets[1].balanceMinor, 2250000);
  });

  testWidgets('tapping the amount brings the keypad back', (tester) async {
    await _transfer(tester);
    await type(tester, '100 000');
    await tapId(tester, SemanticsIds.transferReviewButton);
    expect(byId('${SemanticsIds.addKeyItem}.1'), findsNothing);
    await tapId(tester, SemanticsIds.addAmountText);

    expect(byId('${SemanticsIds.addKeyItem}.1'), findsOneWidget);
    expect(byId(SemanticsIds.transferConfirmButton), findsNothing);
  });

  testWidgets('fits a small phone with large text', (tester) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await _transfer(tester);
    // The square glyphs of the test font put "Tukar" over its middle.
    await tester.ensureVisible(byId(SemanticsIds.addAmountText));
    await tester.pumpAndSettle();
    await tester.tapAt(
      tester.getTopRight(byId(SemanticsIds.addAmountText)) +
          const Offset(-8, 8),
    );
    await type(tester, '100 000');
    await tapId(tester, SemanticsIds.transferReviewButton);

    expect(tester.takeException(), isNull);
  });
}
