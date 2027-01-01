import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/app/router.dart';
import 'package:simpul/core/semantics_ids.dart';
import 'package:simpul/features/money_view/money_view.dart';
import 'package:simpul/features/money_view/money_view_provider.dart';

import '../record/record_robot.dart';
import '../record/server_fixture.dart';
import '../support/fake_auth_repository.dart';
import '../support/fake_money_repository.dart';
import '../support/pump_app.dart';

Future<void> _fill(WidgetTester tester, String id, String text) async {
  await tester.enterText(
    find.descendant(of: byId(id), matching: find.byType(TextField)),
    text,
  );
  await tester.pump();
}

/// Signed in on the server and in the detail of the Budget [key].
Future<(FakeMoneyRepository, ProviderContainer)> _open(
  WidgetTester tester, [
  String key = 'e1',
]) async {
  final (money, container) = await signedIn(tester);
  container.read(routerProvider).go('/budgets/$key');
  await tester.pumpAndSettle();
  return (money, container);
}

const _goal = BudgetView(
  id: 'e3',
  name: 'Dana Darurat',
  remainingMinor: 1000000,
  limitMinor: 6000000,
  target: true,
);

/// Signed in on the server and in the detail of the savings goal [_goal].
Future<FakeMoneyRepository> _openGoal(WidgetTester tester) async {
  final (money, container) = await signedIn(tester);
  money.view = serverView.copyWith(
    budgets: [_goal],
    wallets: [
      serverView.wallets.first.copyWith(
        balanceMinor: 500000,
        freeFundsMinor: 200000,
        pockets: const [],
        budgets: [_goal],
      ),
    ],
  );
  container.invalidate(serverMoneyProvider);
  await tester.pumpAndSettle();
  container.read(routerProvider).go('/budgets/e3');
  await tester.pumpAndSettle();
  return money;
}

/// In the detail of a Budget that is 80.000 short in Jago, where Free Funds
/// hold [free].
Future<FakeMoneyRepository> _openShort(WidgetTester tester, int free) async {
  const short = BudgetView(
    id: 'e1',
    name: 'Makan',
    remainingMinor: -80000,
    limitMinor: 300000,
  );
  final (money, container) = await signedIn(tester);
  money.view = serverView.copyWith(
    budgetSpent: {'e1': 450000},
    budgets: [short],
    wallets: [
      serverView.wallets.first.copyWith(
        balanceMinor: 500000,
        freeFundsMinor: free,
        pockets: const [],
        budgets: [short],
      ),
    ],
  );
  container.invalidate(serverMoneyProvider);
  await tester.pumpAndSettle();
  container.read(routerProvider).go('/budgets/e1');
  await tester.pumpAndSettle();
  return money;
}

void main() {
  const cover = '${SemanticsIds.budgetCoverButton}.a1';

  testWidgets('an overspent Budget is covered from Free Funds there', (
    tester,
  ) async {
    final money = await _openShort(tester, 200000);
    // As the server counts it, not the limit less what is left.
    expect(find.text('Rp 450.000'), findsOneWidget);
    expect(textIn(cover, 'Tutup Rp 80.000 dari Dana Bebas'), findsOneWidget);
    await tapId(tester, cover);

    final call = money.calls.single;
    expect(call.method, 'transferBudgets');
    expect(call.args['accountId'], 'a1');
    expect(call.args['fromBudgetId'], 'ff');
    expect(call.args['toBudgetId'], 'e1');
    expect(call.args['amountMinor'], 80000);
    expect(byId(SemanticsIds.savedUndoButton), findsOneWidget);
  });

  testWidgets('it takes no more than Free Funds hold', (tester) async {
    final money = await _openShort(tester, 30000);
    expect(
      find.text('Jago · Utama kurang Rp 80.000. Dana Bebas di sana Rp 30.000.'),
      findsOneWidget,
    );
    await tapId(tester, cover);
    expect(money.calls.single.args['amountMinor'], 30000);
  });

  testWidgets('with no Free Funds it leads to a transfer', (tester) async {
    final money = await _openShort(tester, 0);
    await tapId(tester, cover);
    expect(byId(SemanticsIds.transferReviewButton), findsOneWidget);
    expect(money.calls, isEmpty);
  });

  testWidgets('a Budget with money left offers no cover', (tester) async {
    await _open(tester);
    expect(byId(cover), findsNothing);
  });

  testWidgets('a Budget takes another icon', (tester) async {
    final (money, _) = await _open(tester);

    await tapId(tester, SemanticsIds.budgetEditButton);
    await tapId(tester, '${SemanticsIds.budgetFormIconItem}.local_cafe');
    await tapId(tester, SemanticsIds.budgetFormSaveButton);

    expect(money.calls.single.method, 'updateBudget');
    expect(money.calls.single.args['icon'], 'local_cafe');
  });

  testWidgets('a Budget is renamed', (tester) async {
    final (money, _) = await _open(tester);

    await tapId(tester, SemanticsIds.budgetEditButton);
    await _fill(tester, SemanticsIds.budgetFormNameInput, 'Makan siang');
    await tapId(tester, SemanticsIds.budgetFormSaveButton);

    expect(money.calls.single.method, 'updateBudget');
    expect(money.calls.single.args, {
      'id': 'e1',
      'name': 'Makan siang',
      'limitMinor': null,
      'targetMinor': null,
      'kind': null,
      'period': null,
      'targetDate': null,
    });
  });

  testWidgets('an empty name sends nothing', (tester) async {
    final (money, _) = await _open(tester);

    await tapId(tester, SemanticsIds.budgetEditButton);
    await _fill(tester, SemanticsIds.budgetFormNameInput, ' ');
    await tapId(tester, SemanticsIds.budgetFormSaveButton);

    expect(money.calls, isEmpty);
    expect(byId(SemanticsIds.budgetFormNameInput), findsOneWidget);
  });

  testWidgets('a name already used says so', (tester) async {
    final (money, _) = await _open(tester);
    money.journalError = problemError(409, 'NAME_TAKEN');

    await tapId(tester, SemanticsIds.budgetEditButton);
    await _fill(tester, SemanticsIds.budgetFormNameInput, 'Bensin');
    await tapId(tester, SemanticsIds.budgetFormSaveButton);

    expect(
      textIn(SemanticsIds.budgetFormErrorText, 'Nama ini sudah dipakai.'),
      findsOne,
    );
  });

  testWidgets('the limit is changed', (tester) async {
    final (money, _) = await _open(tester);

    await tapId(tester, SemanticsIds.budgetEditButton);
    await _fill(tester, SemanticsIds.budgetFormLimitInput, '700000');
    await tapId(tester, SemanticsIds.budgetFormSaveButton);

    expect(money.calls.single.args['limitMinor'], 700000);
    expect(money.calls.single.args['name'], isNull);
  });

  testWidgets('everything at once is one request, nothing is none', (
    tester,
  ) async {
    final (money, _) = await _open(tester);
    await tapId(tester, SemanticsIds.budgetEditButton);
    expect(textIn(SemanticsIds.budgetFormNameInput, 'Makan'), findsOne);
    await tapId(tester, SemanticsIds.budgetFormSaveButton);
    expect(money.calls, isEmpty);

    await tapId(tester, SemanticsIds.budgetEditButton);
    await _fill(tester, SemanticsIds.budgetFormNameInput, 'Jajan');
    await _fill(tester, SemanticsIds.budgetFormLimitInput, '700000');
    await tapId(tester, '${SemanticsIds.budgetFormPeriodItem}.DAILY');
    await tapId(tester, SemanticsIds.budgetFormSaveButton);
    final args = money.calls.single.args;
    expect(
      (args['name'], args['limitMinor'], args['period']),
      ('Jajan', 700000, 'DAILY'),
    );
  });

  testWidgets('a savings goal changes its target, not a limit', (tester) async {
    final money = await _openGoal(tester);

    await tapId(tester, SemanticsIds.budgetEditButton);
    await tapId(tester, SemanticsIds.budgetTargetButton);
    await _fill(tester, SemanticsIds.budgetLimitInput, '8000000');
    await tapId(tester, SemanticsIds.budgetDialogSaveButton);

    expect(money.calls.single.args['targetMinor'], 8000000);
    expect(money.calls.single.args['limitMinor'], isNull);
  });

  testWidgets('removing a target asks first, then sends zero', (tester) async {
    final money = await _openGoal(tester);

    await tapId(tester, SemanticsIds.budgetEditButton);
    await tapId(tester, SemanticsIds.budgetTargetRemoveButton);
    expect(find.text('Hapus target ini?'), findsOneWidget);
    await tapId(tester, SemanticsIds.budgetTargetRemoveCancelButton);
    expect(money.calls, isEmpty);

    await tapId(tester, SemanticsIds.budgetEditButton);
    await tapId(tester, SemanticsIds.budgetTargetRemoveButton);
    await tapId(tester, SemanticsIds.budgetTargetRemoveConfirmButton);

    expect(money.calls.single.method, 'updateBudget');
    expect(money.calls.single.args['id'], 'e3');
    expect(money.calls.single.args['targetMinor'], 0);
    expect(money.calls.single.args['targetDate'], isNull);
  });

  testWidgets('a plain Budget has no target to remove', (tester) async {
    await _open(tester);

    await tapId(tester, SemanticsIds.budgetEditButton);
    expect(byId(SemanticsIds.budgetFormArchiveButton), findsOneWidget);
    expect(byId(SemanticsIds.budgetTargetRemoveButton), findsNothing);
  });

  testWidgets('archiving asks first, then archives and leaves', (tester) async {
    final (money, _) = await _open(tester);

    await tapId(tester, SemanticsIds.budgetEditButton);
    await tapId(tester, SemanticsIds.budgetFormArchiveButton);
    await tapId(tester, SemanticsIds.budgetArchiveCancelButton);
    expect(money.calls, isEmpty);

    await tapId(tester, SemanticsIds.budgetEditButton);
    await tapId(tester, SemanticsIds.budgetFormArchiveButton);
    await tapId(tester, SemanticsIds.budgetArchiveConfirmButton);

    expect(money.calls.single.method, 'archiveBudget');
    expect(money.calls.single.args, {'id': 'e1'});
    expect(byId(SemanticsIds.budgetDetailBackButton), findsNothing);
  });

  testWidgets('a Budget that still holds money says so', (tester) async {
    final (money, _) = await _open(tester);
    money.journalError = problemError(409, 'ENVELOPE_NOT_EMPTY');

    await tapId(tester, SemanticsIds.budgetEditButton);
    await tapId(tester, SemanticsIds.budgetFormArchiveButton);
    await tapId(tester, SemanticsIds.budgetArchiveConfirmButton);

    expect(
      errorText(tester),
      'Budget ini masih berisi uang. Pindahkan dulu, lalu coba lagi.',
    );
    expect(byId(SemanticsIds.budgetDetailBackButton), findsOneWidget);
  });

  testWidgets('the sample offers no changes to a Budget', (tester) async {
    await pumpApp(tester, FakeAuthRepository()..restored = fakeSession());
    final container = ProviderScope.containerOf(
      tester.element(find.byType(MaterialApp)),
    );
    container.read(sampleDataProvider.notifier).use();
    await tester.pumpAndSettle();
    container.read(routerProvider).go('/budgets/Makan');
    await tester.pumpAndSettle();

    expect(byId(SemanticsIds.budgetDetailBackButton), findsOneWidget);
    expect(byId(SemanticsIds.budgetEditButton), findsNothing);
  });
}
