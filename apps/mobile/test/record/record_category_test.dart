import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/core/semantics_ids.dart';
import 'package:simpul/features/money/data/money_repository.dart';
import 'package:simpul/features/money_view/money_view.dart';

import '../support/fake_money_repository.dart';
import '../support/pump_app.dart';
import 'record_robot.dart';
import 'server_fixture.dart';

const _catalog = <JournalCategory>[
  (id: 'c-food', code: 'food_drinks', income: false),
  (id: 'c-groceries', code: 'groceries', income: false),
  (id: 'c-transport', code: 'transport', income: false),
  (id: 'c-salary', code: 'salary', income: true),
];

const _makan = BudgetView(
  id: 'e1',
  name: 'Makan',
  remainingMinor: 300000,
  limitMinor: 300000,
  defaultCategoryId: 'c-food',
);

const _ongkos = BudgetView(
  id: 'e2',
  name: 'Ongkos',
  remainingMinor: 100000,
  limitMinor: 100000,
  defaultCategoryId: 'c-transport',
);

final _view = serverView.copyWith(
  budgets: [_makan, _ongkos],
  wallets: [
    for (final w in serverView.wallets)
      w.id == 'a1'
          ? w.copyWith(
              balanceMinor: w.balanceMinor,
              freeFundsMinor: w.freeFundsMinor,
              pockets: w.pockets,
              budgets: [_makan, _ongkos],
            )
          : w,
  ],
);

Future<FakeMoneyRepository> _open(
  WidgetTester tester, {
  List<JournalCategory> catalog = _catalog,
  Object? catalogError,
}) async {
  // The fake is built inside signedIn, so the catalog is set on first read.
  final (money, _) = await signedIn(
    tester,
    view: _view,
    catalog: catalog,
    catalogError: catalogError,
  );
  await tapId(tester, SemanticsIds.navAddButton);
  await tapId(tester, SemanticsIds.addMenuManualItem);
  return money;
}

/// The code of the category marked as chosen.
String? _picked(WidgetTester tester) => _catalog
    .map((c) => c.code)
    .where(
      (c) => byId('${SemanticsIds.addCategoryOption}.$c').evaluate().isNotEmpty,
    )
    .where((c) => isSelected(tester, '${SemanticsIds.addCategoryOption}.$c'))
    .firstOrNull;

void main() {
  testWidgets('a long list shows a few, the chosen one first, then all', (
    tester,
  ) async {
    await _open(
      tester,
      catalog: [
        for (final code in [
          'bills',
          'shopping',
          'health',
          'entertainment',
          'education',
          'transport',
          'food_drinks',
        ])
          (id: 'c-$code', code: code, income: false),
      ],
    );
    String chip(String code) => '${SemanticsIds.addCategoryOption}.$code';
    expect(byId(chip('education')), findsOneWidget);
    expect(byId(chip('food_drinks')), findsNothing);

    await tapId(tester, SemanticsIds.addCategoryButton);
    await tapId(tester, chip('food_drinks'));
    await tapId(tester, SemanticsIds.addCategoryButton);
    expect(isSelected(tester, chip('food_drinks')), isTrue);
    expect(byId(chip('education')), findsNothing);
  });

  testWidgets('an expense takes the default category of its Budget', (
    tester,
  ) async {
    final money = await _open(tester);
    await tapId(tester, SemanticsIds.addBudgetButton);
    await tapId(tester, '${SemanticsIds.addBudgetOption}.e1');

    expect(_picked(tester), 'food_drinks');
    await type(tester, '5 000');
    await tapId(tester, SemanticsIds.addSaveButton);

    expect(money.calls.single.args['categoryId'], 'c-food');
  });

  testWidgets('a picked category replaces the default; only expense ones', (
    tester,
  ) async {
    final money = await _open(tester);
    await tapId(tester, SemanticsIds.addBudgetButton);
    await tapId(tester, '${SemanticsIds.addBudgetOption}.e1');

    expect(find.text('Gaji'), findsNothing);
    await tapId(tester, '${SemanticsIds.addCategoryOption}.transport');
    await type(tester, '5 000');
    await tapId(tester, SemanticsIds.addSaveButton);

    expect(money.calls.single.args['categoryId'], 'c-transport');
  });

  testWidgets('income offers income categories and sends the pick', (
    tester,
  ) async {
    final money = await _open(tester);
    await tapId(tester, SemanticsIds.addKindButton);
    await tapId(tester, '${SemanticsIds.addKindItem}.income');

    expect(_picked(tester), isNull);
    expect(find.text('Makan & minum'), findsNothing);
    await tapId(tester, '${SemanticsIds.addCategoryOption}.salary');
    await type(tester, '5 000');
    await tapId(tester, SemanticsIds.addSaveButton);

    expect(money.calls.single.method, 'income');
    expect(money.calls.single.args['categoryId'], 'c-salary');
  });

  testWidgets('without a pick or a default the server is left to decide', (
    tester,
  ) async {
    final money = await _open(tester);
    await type(tester, '5 000');
    await tapId(tester, SemanticsIds.addSaveButton);

    expect(money.calls.single.args.containsKey('categoryId'), isFalse);
  });

  testWidgets('an unreadable catalog hides the chip and still saves', (
    tester,
  ) async {
    final money = await _open(
      tester,
      catalogError: DioException.connectionTimeout(
        timeout: const Duration(seconds: 1),
        requestOptions: RequestOptions(path: '/onboarding/catalog'),
      ),
    );

    expect(find.text('Makan & minum'), findsNothing);
    await type(tester, '5 000');
    await tapId(tester, SemanticsIds.addSaveButton);
    expect(money.calls.single.args.containsKey('categoryId'), isFalse);
  });

  testWidgets('the catalog is read once for the session', (tester) async {
    final money = await _open(tester);
    await type(tester, '5 000');
    await tapId(tester, SemanticsIds.addKindButton);
    await tapId(tester, '${SemanticsIds.addKindItem}.income');

    expect(money.catalogReads, 1);
  });

  testWidgets('a new Budget brings its own default after a manual pick', (
    tester,
  ) async {
    final money = await _open(tester);
    await tapId(tester, SemanticsIds.addBudgetButton);
    await tapId(tester, '${SemanticsIds.addBudgetOption}.e1');
    await tapId(tester, '${SemanticsIds.addCategoryOption}.groceries');
    expect(_picked(tester), 'groceries');

    await tapId(tester, SemanticsIds.addBudgetButton);
    await tapId(tester, '${SemanticsIds.addBudgetOption}.e2');
    expect(_picked(tester), 'transport');
    await type(tester, '5 000');
    await tapId(tester, SemanticsIds.addSaveButton);

    expect(money.calls.single.args['categoryId'], 'c-transport');
  });

  testWidgets('switching income and expense drops the pick', (tester) async {
    await _open(tester);
    await tapId(tester, SemanticsIds.addBudgetButton);
    await tapId(tester, '${SemanticsIds.addBudgetOption}.e1');
    await tapId(tester, '${SemanticsIds.addCategoryOption}.transport');

    await tapId(tester, SemanticsIds.addKindButton);

    await tapId(tester, '${SemanticsIds.addKindItem}.income');
    expect(_picked(tester), isNull);

    // Back on expense the Budget's default applies, not the old pick.
    await tapId(tester, SemanticsIds.addKindButton);
    await tapId(tester, '${SemanticsIds.addKindItem}.expense');
    expect(_picked(tester), 'food_drinks');
  });

  testWidgets('another Wallet starts the category over', (tester) async {
    await _open(tester);
    await tapId(tester, SemanticsIds.addBudgetButton);
    await tapId(tester, '${SemanticsIds.addBudgetOption}.e1');
    await tapId(tester, '${SemanticsIds.addCategoryOption}.transport');

    await tapId(tester, SemanticsIds.addAccountButton);
    await tapId(tester, '${SemanticsIds.addAccountOption}.w2.p1');

    expect(_picked(tester), isNull);
  });

  testWidgets('a prefilled category can be taken off', (tester) async {
    final money = await _open(tester);
    await tapId(tester, SemanticsIds.addBudgetButton);
    await tapId(tester, '${SemanticsIds.addBudgetOption}.e1');
    expect(_picked(tester), 'food_drinks');

    await tapId(tester, '${SemanticsIds.addCategoryOption}.food_drinks');

    expect(_picked(tester), isNull);
    await type(tester, '5 000');
    await tapId(tester, SemanticsIds.addSaveButton);
    expect(money.calls.single.args.containsKey('categoryId'), isFalse);
  });
}
