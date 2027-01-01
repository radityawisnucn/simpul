import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/app/router.dart';
import 'package:simpul/core/semantics_ids.dart';
import 'package:simpul/features/home/presentation/home_blocks.dart';
import 'package:simpul/features/money_view/envelopes.dart';
import 'package:simpul/features/money_view/money_view.dart';
import 'package:simpul/l10n/gen/app_localizations.dart';

import '../record/record_robot.dart';
import '../record/server_fixture.dart';
import '../support/fake_auth_repository.dart';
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
    await tapId(tester, '${SemanticsIds.budgetFormIconItem}.local_gas_station');
    await tapId(tester, SemanticsIds.budgetFormSaveButton);

    expect(money.createdBudgets, [
      {
        'name': 'Bensin',
        'kind': 'NEEDS',
        'period': 'MONTHLY',
        'limitMinor': 300000,
        'icon': 'local_gas_station',
      },
    ]);
    expect(money.loads, greaterThan(loads));
    expect(byId(SemanticsIds.budgetsNewButton), findsOneWidget);
  });

  testWidgets('a category names the Budget and is sent with it', (
    tester,
  ) async {
    final (money, container) = await signedIn(
      tester,
      catalog: [
        (id: 'c-food', code: 'food_drinks', income: false),
        (id: 'c-coffee', code: 'food_drinks.coffee_snacks', income: false),
        (id: 'c-salary', code: 'salary', income: true),
      ],
    );
    container.read(routerProvider).go('/envelopes/new');
    await tester.pumpAndSettle();
    String item(String code) => '${SemanticsIds.budgetFormCategoryItem}.$code';
    await tapId(tester, SemanticsIds.budgetFormCategoryButton);
    expect(byId(item('salary')), findsNothing);
    await tapId(tester, item('food_drinks'));
    await tapId(tester, item('food_drinks.coffee_snacks'));
    await enter(tester, SemanticsIds.budgetFormLimitInput, '200000');
    await tapId(tester, SemanticsIds.budgetFormSaveButton);
    final made = money.createdBudgets.single;
    expect(
      (made['name'], made['icon'], made['categoryId']),
      ('Kopi & jajan', 'local_cafe', 'c-coffee'),
    );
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

  testWidgets('a lost answer reloads, and the retry finds the Budget made', (
    tester,
  ) async {
    final (money, container) = await signedIn(tester);
    container.read(routerProvider).go('/budgets');
    await tester.pumpAndSettle();
    await tapId(tester, SemanticsIds.budgetsNewButton);
    await enter(tester, SemanticsIds.budgetFormNameInput, 'Bensin');
    await enter(tester, SemanticsIds.budgetFormLimitInput, '300000');
    final loads = money.loads;

    money.createError = DioException.connectionTimeout(
      timeout: const Duration(seconds: 1),
      requestOptions: RequestOptions(path: '/envelopes'),
    );
    await tapId(tester, SemanticsIds.budgetFormSaveButton);
    expect(money.loads, greaterThan(loads));
    expect(byId(SemanticsIds.budgetFormErrorText), findsOneWidget);

    money.createError = problemError(409, 'NAME_TAKEN');
    await tapId(tester, SemanticsIds.budgetFormSaveButton);

    expect(byId(SemanticsIds.budgetsNewButton), findsOneWidget);
  });

  testWidgets('the Budget limit is named as such', (tester) async {
    final (money, container) = await signedIn(tester);
    money.createError = problemError(409, 'LIMIT_REACHED');
    container.read(routerProvider).go('/budgets');
    await tester.pumpAndSettle();
    await tapId(tester, SemanticsIds.budgetsNewButton);
    await enter(tester, SemanticsIds.budgetFormNameInput, 'Bensin');
    await enter(tester, SemanticsIds.budgetFormLimitInput, '300000');
    await tapId(tester, SemanticsIds.budgetFormSaveButton);

    expect(find.textContaining('batas jumlah Budget'), findsOneWidget);
  });

  testWidgets('a name is measured in characters, as the server does', (
    tester,
  ) async {
    final (money, container) = await signedIn(tester);
    container.read(routerProvider).go('/budgets');
    await tester.pumpAndSettle();
    await tapId(tester, SemanticsIds.budgetsNewButton);
    await enter(tester, SemanticsIds.budgetFormNameInput, '\u{1F697}' * 30);
    await enter(tester, SemanticsIds.budgetFormLimitInput, '300000');
    await tapId(tester, SemanticsIds.budgetFormSaveButton);

    expect(money.createdBudgets, hasLength(1));
  });

  testWidgets('a Budget nothing was put in shows no progress', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: BudgetRow(
            const BudgetView(
              name: 'Bensin',
              remainingMinor: 0,
              limitMinor: 300000,
              unfunded: true,
            ),
            (minor) => '$minor',
          ),
        ),
      ),
    );

    final bar = tester.widget<CircularProgressIndicator>(
      find.byType(CircularProgressIndicator),
    );
    expect(bar.value, 0);
  });
}
