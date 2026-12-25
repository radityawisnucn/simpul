import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/core/semantics_ids.dart';
import 'package:simpul/features/allocate/domain/allocation.dart';
import 'package:simpul/features/budgets/domain/slide_amount.dart';
import 'package:simpul/features/budgets/presentation/target_stack.dart';
import 'package:simpul/features/money_view/money_view.dart';

import '../record/record_robot.dart';
import '../record/server_fixture.dart';
import '../support/fake_auth_repository.dart';
import '../support/pump_app.dart';

BudgetView _goal(String id, String name, int saved, int target) => BudgetView(
  id: id,
  name: name,
  remainingMinor: saved,
  limitMinor: target,
  target: true,
);

MoneyView _view({int free = 400000}) {
  final budgets = [
    _goal('g1', 'Liburan Bali', 200000, 1000000),
    _goal('g2', 'Laptop', 50000, 5000000),
  ];
  return MoneyView(
    currency: 'IDR',
    budgets: budgets,
    freeFundsMinor: free,
    wallets: [
      WalletView(
        id: 'a1',
        institutionCode: 'jago',
        institutionName: 'Jago',
        name: 'Utama',
        currency: 'IDR',
        budgeted: true,
        balanceMinor: 250000 + free,
        freeFundsMinor: free,
        budgets: budgets,
      ),
    ],
  );
}

String _band(String id) => '${SemanticsIds.budgetsItem}.$id';

void main() {
  test('the slider goes from nothing to exactly all of it, never past', () {
    for (final max in [1, 39, 47, 400000, 1234567, 999999999999]) {
      var last = 0;
      for (var s = 0; s <= slideStops; s++) {
        final a = slideAmount(max, s);
        expect(a, greaterThanOrEqualTo(last), reason: '$max at $s');
        expect(a, lessThanOrEqualTo(max));
        last = a;
      }
      expect(last, max);
      expect(slideAmount(max, 0), 0);
    }
    // Stops in between are round figures.
    expect(slideAmount(1234567, 10) % 10000, 0);
    expect(slideAmount(0, 5), 0);
  });

  test('a goal gets the mark its name asks for', () {
    expect(targetIcon('Liburan Bali'), isNot(targetIcon('Laptop')));
    expect(targetIcon('Dana Darurat'), isNot(targetIcon('Apa saja')));
  });

  testWidgets('one goal is open at a time', (tester) async {
    await signedIn(tester, view: _view());
    await tapId(tester, SemanticsIds.navGoalsTab);
    expect(
      textIn(
        SemanticsIds.targetsSummaryText,
        '2 target · Rp 250.000 tersimpan',
      ),
      findsOneWidget,
    );
    expect(find.text('Rp 800.000 lagi'), findsOneWidget);

    await tapId(tester, _band('g2'));
    expect(find.text('Rp 800.000 lagi'), findsNothing);
    expect(find.text('Rp 4.950.000 lagi'), findsOneWidget);
    expect(byId(SemanticsIds.targetSlider), findsOneWidget);
  });

  testWidgets('sliding picks an amount and the button saves it', (
    tester,
  ) async {
    final (money, _) = await signedIn(tester, view: _view());
    await tapId(tester, SemanticsIds.navGoalsTab);
    expect(byId(SemanticsIds.targetAddButton), findsNothing);

    await tester.ensureVisible(byId(SemanticsIds.targetSlider));
    await tester.pumpAndSettle();
    await tester.dragFrom(
      tester.getTopLeft(byId(SemanticsIds.targetSlider)) + const Offset(28, 28),
      const Offset(3000, 0),
    );
    await tester.pumpAndSettle();
    // Letting go saves nothing yet. All of the Free Funds, not of the goal.
    expect(money.calls, isEmpty);
    expect(find.text('Rp 400.000 lagi'), findsOneWidget);

    await tapId(tester, SemanticsIds.targetAddButton);
    final call = money.calls.single;
    expect(call.method, 'allocate');
    expect(call.args['accountId'], 'a1');
    expect(call.args['lines'], [
      const BudgetShare(budgetId: 'g1', amountMinor: 400000),
    ]);
    expect(find.text('Rp 400.000 masuk ke Liburan Bali'), findsOneWidget);
  });

  testWidgets('a save that fails says so and can be sent again', (
    tester,
  ) async {
    final (money, _) = await signedIn(tester, view: _view());
    await tapId(tester, SemanticsIds.navGoalsTab);
    await tapId(tester, SemanticsIds.targetSlider);
    money.journalError = problemError(409, 'INSUFFICIENT_FUNDS');
    await tapId(tester, SemanticsIds.targetAddButton);

    expect(byId(SemanticsIds.targetAddErrorText), findsOneWidget);
    expect(byId(SemanticsIds.targetAddButton), findsOneWidget);
  });

  testWidgets('without Free Funds there is nothing to slide', (tester) async {
    await signedIn(tester, view: _view(free: 0));
    await tapId(tester, SemanticsIds.navGoalsTab);
    expect(byId(SemanticsIds.targetSlider), findsNothing);
    expect(
      find.text('Dana Bebas kosong. Catat pemasukan dulu.'),
      findsOneWidget,
    );
  });
}
