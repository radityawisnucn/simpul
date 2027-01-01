import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/app/router.dart';
import 'package:simpul/core/semantics_ids.dart';
import 'package:simpul/features/setup/domain/setup_draft.dart';
import 'package:simpul/features/setup/presentation/setup_controller.dart';
import 'package:simpul/core/design/grouped_digits.dart';

import '../support/fake_auth_repository.dart';
import '../support/pump_app.dart';

SetupWallet _wallet({
  int balance = 2000000,
  String name = 'Gaji',
  String id = 'w1',
  List<SetupPocket> pockets = const [],
}) => SetupWallet(
  id: id,
  name: name,
  institutionCode: 'bca',
  institutionName: 'BCA',
  type: WalletType.bank,
  currency: 'IDR',
  budgeted: true,
  balanceMinor: balance,
  pockets: pockets,
);

SetupBudget _budget(String id, String leaf, String name, int amount) =>
    SetupBudget(
      id: id,
      leafId: leaf,
      name: name,
      kind: BudgetKind.limit,
      amountMinor: amount,
    );

SetupDraft _two() => const SetupDraft()
    .saveWallet(_wallet())
    .saveBudget(_budget('b1', 'w1', 'Makan', 1000000))
    .saveBudget(_budget('b2', 'w1', 'Hiburan', 500000));

const _split = [
  SetupPocket(id: 'p1', name: 'Harian', amountMinor: 2000000),
  SetupPocket(id: 'p2', name: 'Tabungan', amountMinor: 0),
];

Future<ProviderContainer> _open(WidgetTester tester, String route) async {
  await pumpApp(
    tester,
    FakeAuthRepository()..restored = fakeSession(isOnboarded: false),
  );
  final container = ProviderScope.containerOf(
    tester.element(byId(SemanticsIds.setupNextButton)),
  );
  container.read(routerProvider).go(route);
  await tester.pumpAndSettle();
  return container;
}

String _location(ProviderContainer c) =>
    c.read(routerProvider).routerDelegate.currentConfiguration.uri.path;

void main() {
  test('a smaller balance keeps the budgets and flags them', () {
    final draft = _two().saveWallet(_wallet(balance: 1400000));

    expect(draft.activeBudgets, hasLength(2));
    expect(draft.freeFunds('w1'), -100000);
    expect(draft.budgetsFit, isFalse);
  });

  test('budgets follow the money into pockets and back', () {
    var draft = _two().saveWallet(_wallet(pockets: _split));
    expect(draft.activeBudgets.map((b) => b.leafId), ['p1', 'p1']);

    // The same name in two pockets becomes one budget again.
    draft = draft.saveBudget(_budget('b3', 'p2', 'Makan', 1000));
    draft = draft.saveWallet(_wallet());

    expect(draft.activeBudgets.map((b) => (b.leafId, b.name, b.amountMinor)), {
      ('w1', 'Makan', 1001000),
      ('w1', 'Hiburan', 500000),
    });
  });

  test('switching the base currency away and back loses nothing', () {
    var draft = _two().saveWallet(
      const SetupWallet(
        id: 'usd',
        name: 'Dolar',
        institutionCode: 'other',
        institutionName: 'Wise',
        type: WalletType.bank,
        currency: 'USD',
        budgeted: true,
        balanceMinor: 100,
      ),
    );
    draft = draft.withBaseCurrency('USD');
    expect(draft.budgetLeaves.map((l) => l.id), ['usd']);
    expect(draft.activeBudgets, isEmpty);

    draft = draft.withBaseCurrency('IDR');
    expect(draft.budgetLeaves.map((l) => l.id), ['w1']);
    expect(draft.activeBudgets, hasLength(2));
  });

  test('look-alike pockets are told apart by their wallet', () {
    final draft = const SetupDraft()
        .saveWallet(_wallet(pockets: _split))
        .saveWallet(
          _wallet(
            id: 'w2',
            name: 'Bisnis',
            pockets: const [
              SetupPocket(id: 'p3', name: 'Harian', amountMinor: 2000000),
            ],
          ),
        );

    expect(draft.labelOf(draft.leaves[0]), 'BCA · Gaji · Harian');
    expect(draft.labelOf(draft.leaves[1]), 'BCA · Tabungan');
  });

  test('a pasted amount with cents does not grow a hundredfold', () {
    final formatter = GroupedDigits('id');
    String paste(String text) => formatter
        .formatEditUpdate(TextEditingValue.empty, TextEditingValue(text: text))
        .text;

    expect(paste('Rp3.250.000,00'), '3.250.000');
    expect(paste('3,250,000.00'), '3.250.000');
    // Deleting a digit is not a paste.
    expect(
      formatter
          .formatEditUpdate(
            const TextEditingValue(text: '1.000'),
            const TextEditingValue(text: '1.00'),
          )
          .text,
      '100',
    );
    // Over the limit keeps the old value.
    expect(paste('1000000000000'), '');
  });

  testWidgets('a two-week payday needs a date before continuing', (
    tester,
  ) async {
    final container = await _open(tester, '/setup/choose');
    container.read(setupControllerProvider.notifier).apply((_) => _two());
    container.read(routerProvider).go('/setup/income');
    await tester.pumpAndSettle();
    await tester.tap(byId('${SemanticsIds.setupFrequencyItem}.biweekly'));
    await tester.pumpAndSettle();
    await tester.tap(byId(SemanticsIds.setupNextButton));
    await tester.pumpAndSettle();

    expect(_location(container), '/setup/income');
  });

  testWidgets('unknown or unfinished setup routes are sent back', (
    tester,
  ) async {
    final container = await _open(tester, '/setup/nope');
    expect(_location(container), '/setup/choose');

    container
        .read(setupControllerProvider.notifier)
        .apply((d) => _two().saveWallet(_wallet(balance: 100)));
    for (final route in ['/setup/review', '/setup/done']) {
      container.read(routerProvider).go(route);
      await tester.pumpAndSettle();
      expect(_location(container), '/setup/budgets', reason: route);
    }
  });
}
