import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/app/router.dart';
import 'package:simpul/core/semantics_ids.dart';
import 'package:simpul/features/money_view/envelopes.dart';
import 'package:simpul/features/money_view/money_view.dart';

import '../record/record_robot.dart';
import '../record/server_fixture.dart';
import '../support/pump_app.dart';

void main() {
  test('a Budget with no money is still listed', () {
    const view = MoneyView(
      currency: 'IDR',
      wallets: [],
      budgets: [
        BudgetView(id: 'e1', name: 'Bensin', remainingMinor: 0, limitMinor: 0),
      ],
      freeFundsMinor: 0,
      spentMinor: 0,
      incomeMinor: 0,
      plannedIncomeMinor: 0,
    );

    expect(envelopesOf(view).map((e) => e.name), ['Bensin']);
  });

  testWidgets('Budget baru creates a spending Budget with its limit', (
    tester,
  ) async {
    final (money, container) = await signedIn(tester);
    container.read(routerProvider).go('/budgets');
    await tester.pumpAndSettle();
    await tapId(tester, SemanticsIds.budgetsNewButton);
    final loads = money.loads;

    await enter(tester, SemanticsIds.budgetFormNameInput, ' Bensin ');
    await tapId(tester, '${SemanticsIds.budgetFormPeriodItem}.MONTHLY');
    await enter(tester, SemanticsIds.budgetFormLimitInput, '300000');
    await tapId(tester, SemanticsIds.budgetFormSaveButton);

    expect(money.createdBudgets, [
      {
        'name': 'Bensin',
        'kind': 'NEEDS',
        'period': 'MONTHLY',
        'limitMinor': 300000,
      },
    ]);
    expect(money.loads, greaterThan(loads));
    expect(byId(SemanticsIds.budgetsNewButton), findsOneWidget);
  });

  testWidgets('a name or limit that is missing blocks Save', (tester) async {
    final (money, container) = await signedIn(tester);
    container.read(routerProvider).go('/budgets');
    await tester.pumpAndSettle();
    await tapId(tester, SemanticsIds.budgetsNewButton);

    await tapId(tester, SemanticsIds.budgetFormSaveButton);
    expect(byId(SemanticsIds.budgetFormErrorText), findsOneWidget);

    await enter(tester, SemanticsIds.budgetFormNameInput, 'Bensin');
    await tapId(tester, '${SemanticsIds.budgetFormPeriodItem}.MONTHLY');
    await tapId(tester, SemanticsIds.budgetFormSaveButton);
    expect(byId(SemanticsIds.budgetFormErrorText), findsOneWidget);
    expect(money.createdBudgets, isEmpty);
  });
}
