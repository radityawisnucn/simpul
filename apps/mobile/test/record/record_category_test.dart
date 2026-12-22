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
  return money;
}

void main() {
  testWidgets('an expense takes the default category of its Budget', (
    tester,
  ) async {
    final money = await _open(tester);
    await tapId(tester, SemanticsIds.addBudgetButton);
    await tapId(tester, '${SemanticsIds.addBudgetOption}.e1');

    expect(
      textIn(SemanticsIds.addCategoryButton, 'Makan & minum'),
      findsOneWidget,
    );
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
    await tapId(tester, SemanticsIds.addCategoryButton);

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
    await tapId(tester, '${SemanticsIds.addKindItem}.income');

    expect(byId(SemanticsIds.addCategoryButton), findsOneWidget);
    expect(textIn(SemanticsIds.addCategoryButton, 'Kategori'), findsOneWidget);
    await tapId(tester, SemanticsIds.addCategoryButton);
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

    expect(byId(SemanticsIds.addCategoryButton), findsNothing);
    await type(tester, '5 000');
    await tapId(tester, SemanticsIds.addSaveButton);
    expect(money.calls.single.args.containsKey('categoryId'), isFalse);
  });

  testWidgets('the catalog is read once for the session', (tester) async {
    final money = await _open(tester);
    await type(tester, '5 000');
    await tapId(tester, '${SemanticsIds.addKindItem}.income');

    expect(money.catalogReads, 1);
  });

  testWidgets('a new Budget brings its own default after a manual pick', (
    tester,
  ) async {
    final money = await _open(tester);
    await tapId(tester, SemanticsIds.addBudgetButton);
    await tapId(tester, '${SemanticsIds.addBudgetOption}.e1');
    await tapId(tester, SemanticsIds.addCategoryButton);
    await tapId(tester, '${SemanticsIds.addCategoryOption}.groceries');
    expect(
      textIn(SemanticsIds.addCategoryButton, 'Belanja harian'),
      findsOneWidget,
    );

    await tapId(tester, SemanticsIds.addBudgetButton);
    await tapId(tester, '${SemanticsIds.addBudgetOption}.e2');
    expect(
      textIn(SemanticsIds.addCategoryButton, 'Transportasi'),
      findsOneWidget,
    );
    await type(tester, '5 000');
    await tapId(tester, SemanticsIds.addSaveButton);

    expect(money.calls.single.args['categoryId'], 'c-transport');
  });

  testWidgets('switching income and expense drops the pick', (tester) async {
    await _open(tester);
    await tapId(tester, SemanticsIds.addBudgetButton);
    await tapId(tester, '${SemanticsIds.addBudgetOption}.e1');
    await tapId(tester, SemanticsIds.addCategoryButton);
    await tapId(tester, '${SemanticsIds.addCategoryOption}.transport');

    await tapId(tester, '${SemanticsIds.addKindItem}.income');
    expect(textIn(SemanticsIds.addCategoryButton, 'Kategori'), findsOneWidget);

    // Back on expense the Budget's default applies, not the old pick.
    await tapId(tester, '${SemanticsIds.addKindItem}.expense');
    expect(
      textIn(SemanticsIds.addCategoryButton, 'Makan & minum'),
      findsOneWidget,
    );
  });

  testWidgets('another Wallet starts the category over', (tester) async {
    await _open(tester);
    await tapId(tester, SemanticsIds.addBudgetButton);
    await tapId(tester, '${SemanticsIds.addBudgetOption}.e1');
    await tapId(tester, SemanticsIds.addCategoryButton);
    await tapId(tester, '${SemanticsIds.addCategoryOption}.transport');

    await tapId(tester, SemanticsIds.addAccountButton);
    await tapId(tester, '${SemanticsIds.addAccountOption}.w2.p1');

    expect(textIn(SemanticsIds.addCategoryButton, 'Kategori'), findsOneWidget);
  });

  testWidgets('a prefilled category can be taken off', (tester) async {
    final money = await _open(tester);
    await tapId(tester, SemanticsIds.addBudgetButton);
    await tapId(tester, '${SemanticsIds.addBudgetOption}.e1');
    expect(
      textIn(SemanticsIds.addCategoryButton, 'Makan & minum'),
      findsOneWidget,
    );

    await tapId(tester, SemanticsIds.addCategoryButton);
    await tapId(tester, '${SemanticsIds.addCategoryOption}.none');

    expect(textIn(SemanticsIds.addCategoryButton, 'Kategori'), findsOneWidget);
    await type(tester, '5 000');
    await tapId(tester, SemanticsIds.addSaveButton);
    expect(money.calls.single.args.containsKey('categoryId'), isFalse);
  });
}
