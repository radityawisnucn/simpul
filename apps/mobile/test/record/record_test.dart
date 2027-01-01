import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/core/semantics_ids.dart';
import 'package:simpul/features/money_view/money_view_provider.dart';

import '../support/fake_auth_repository.dart';
import '../support/pump_app.dart';
import 'record_robot.dart';
import 'server_fixture.dart' show canPress;

/// Signed in with sample data, on the Add screen.
Future<ProviderContainer> _add(WidgetTester tester) async {
  await pumpApp(tester, FakeAuthRepository()..restored = fakeSession());
  final container = ProviderScope.containerOf(
    tester.element(find.byType(MaterialApp)),
  );
  container.read(sampleDataProvider.notifier).use();
  await tester.pumpAndSettle();
  await tapId(tester, SemanticsIds.navAddButton);
  await tapId(tester, SemanticsIds.addMenuManualItem);
  return container;
}

bool _canSave(WidgetTester tester) =>
    canPress(tester, SemanticsIds.addSaveButton);

void main() {
  testWidgets('spending from a Budget shows on Home', (tester) async {
    await _add(tester);
    expect(_canSave(tester), isFalse);

    await tapId(tester, SemanticsIds.addBudgetButton);
    await tapId(tester, '${SemanticsIds.addBudgetOption}.Makan');
    await type(tester, '25 000');
    expect(
      textIn(
        SemanticsIds.addHintText,
        'Sisa Makan di Jago · Harian Rp 620.000',
      ),
      findsOneWidget,
    );
    await tapId(tester, SemanticsIds.addSaveButton);

    expect(textIn(SemanticsIds.homeTotalText, 'Rp 9.637.500'), findsOneWidget);
    await tapId(tester, '${SemanticsIds.homeTile}.budgets');
    expect(find.text('Rp 595.000'), findsOneWidget);
    expect(
      textIn(SemanticsIds.messageCard, 'Rp 25.000 · Jago · Harian'),
      findsOneWidget,
    );
  });

  testWidgets('the next entry starts from the last used Budget', (
    tester,
  ) async {
    await _add(tester);
    await tapId(tester, SemanticsIds.addBudgetButton);
    await tapId(tester, '${SemanticsIds.addBudgetOption}.Makan');
    await type(tester, '25 000');
    await tapId(tester, SemanticsIds.addSaveButton);

    await tapId(tester, SemanticsIds.navAddButton);

    await tapId(tester, SemanticsIds.addMenuManualItem);

    expect(textIn(SemanticsIds.addBudgetButton, 'Makan'), findsOneWidget);
  });

  testWidgets('the keypad adds up', (tester) async {
    await _add(tester);
    await type(tester, '1 000 + 2 000');
    expect(textIn(SemanticsIds.addAmountText, 'Rp 3.000'), findsOneWidget);
    await tapId(tester, '${SemanticsIds.addKeyItem}.back');
    expect(textIn(SemanticsIds.addAmountText, 'Rp 1.200'), findsOneWidget);
  });

  testWidgets('over a Budget warns, over the balance blocks', (tester) async {
    await _add(tester);
    await tapId(tester, SemanticsIds.addBudgetButton);
    await tapId(tester, '${SemanticsIds.addBudgetOption}.Makan');

    await type(tester, '7 0 0 000');
    expect(
      textIn(
        SemanticsIds.addWarningText,
        'Makan akan lewat Rp 80.000. Tetap bisa disimpan.',
      ),
      findsOneWidget,
    );
    expect(_canSave(tester), isTrue);

    await type(tester, '0');
    expect(
      textIn(
        SemanticsIds.addWarningText,
        'Saldo Jago · Harian kurang Rp 5.750.000.',
      ),
      findsOneWidget,
    );
    expect(_canSave(tester), isFalse);
  });

  testWidgets('income goes to Dana Bebas of the chosen Wallet', (tester) async {
    final container = await _add(tester);
    await tapId(tester, SemanticsIds.addKindButton);
    await tapId(tester, '${SemanticsIds.addKindItem}.income');
    await tapId(tester, SemanticsIds.addAccountButton);
    await tapId(tester, '${SemanticsIds.addAccountOption}.s2');
    expect(byId(SemanticsIds.addBudgetButton), findsNothing);

    await type(tester, '100 000');
    await tapId(tester, SemanticsIds.addSaveButton);

    final view = container.read(moneyViewProvider);
    expect(view.wallets[1].freeFundsMinor, 2140000);
    expect(view.incomeMinor, 8600000);
  });
}
