import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/app/router.dart';
import 'package:simpul/core/semantics_ids.dart';
import 'package:simpul/features/money_view/money_view.dart';
import 'package:simpul/features/money_view/money_view_provider.dart';

import '../record/record_robot.dart';
import '../support/fake_auth_repository.dart';
import '../support/pump_app.dart';

Future<ProviderContainer> _open(WidgetTester tester) async {
  await pumpApp(tester, FakeAuthRepository()..restored = fakeSession());
  final container = ProviderScope.containerOf(
    tester.element(find.byType(MaterialApp)),
  );
  container.read(sampleDataProvider.notifier).use();
  await tester.pumpAndSettle();
  // The sample's BCA Wallet has Free Funds and the Budget Internet.
  unawaited(container.read(routerProvider).push('/allocate?account=s2'));
  await tester.pumpAndSettle();
  return container;
}

void main() {
  testWidgets('a demo allocates in memory and calls no server', (tester) async {
    final container = await _open(tester);
    final before = container.read(moneyViewProvider);

    await tester.enterText(
      find.descendant(
        of: byId('${SemanticsIds.allocateRowInput}.Internet'),
        matching: find.byType(TextField),
      ),
      '100000',
    );
    await tester.pumpAndSettle();
    await tapId(tester, SemanticsIds.allocateSaveButton);

    final after = container.read(moneyViewProvider);
    expect(after.freeFundsMinor, before.freeFundsMinor - 100000);
    int internet(MoneyView v) => v.wallets
        .firstWhere((w) => w.id == 's2')
        .budgets
        .firstWhere((b) => b.name == 'Internet')
        .remainingMinor;
    expect(internet(after), internet(before) + 100000);
    expect(byId(SemanticsIds.allocateSaveButton), findsNothing);
  });

  testWidgets('Repeat last and Fill shortfalls are not offered', (
    tester,
  ) async {
    await _open(tester);

    expect(byId(SemanticsIds.allocateRepeatButton), findsNothing);
    expect(byId(SemanticsIds.allocateFillButton), findsNothing);
  });

  testWidgets('a total above Free Funds still cannot save', (tester) async {
    await _open(tester);
    await tester.enterText(
      find.descendant(
        of: byId('${SemanticsIds.allocateRowInput}.Internet'),
        matching: find.byType(TextField),
      ),
      '999999999',
    );
    await tester.pumpAndSettle();

    expect(byId(SemanticsIds.allocateErrorText), findsOneWidget);
    expect(
      tester
          .widget<FilledButton>(
            find.descendant(
              of: byId(SemanticsIds.allocateSaveButton),
              matching: find.byType(FilledButton),
            ),
          )
          .onPressed,
      isNull,
    );
  });
}
