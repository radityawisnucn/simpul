import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/features/setup/domain/setup_draft.dart';

SetupWallet _wallet({
  String id = 'w1',
  int balance = 3250000,
  String currency = 'IDR',
  bool budgeted = true,
  List<SetupPocket> pockets = const [],
}) => SetupWallet(
  id: id,
  name: 'Utama',
  institutionCode: 'jago',
  institutionName: 'Jago',
  type: WalletType.bank,
  currency: currency,
  budgeted: budgeted,
  balanceMinor: balance,
  pockets: pockets,
);

SetupBudget _budget(String leaf, int amount, {String id = 'b1'}) => SetupBudget(
  id: id,
  leafId: leaf,
  name: 'Makan',
  kind: BudgetKind.limit,
  amountMinor: amount,
);

void main() {
  test('budgets take from a leaf and the rest is Free Funds', () {
    final draft = const SetupDraft()
        .saveWallet(_wallet())
        .saveBudget(_budget('w1', 620000));

    expect(draft.totalMinor('IDR'), 3250000);
    expect(draft.freeFunds('w1'), 2630000);
  });

  test('a budget cannot take more than its leaf holds', () {
    final draft = const SetupDraft().saveWallet(_wallet(balance: 100));

    expect(draft.canBudget('w1', 101), isFalse);
    expect(draft.canBudget('w1', 100), isTrue);
  });

  test('pockets become the leaves and must add up to the balance', () {
    var draft = const SetupDraft().saveWallet(
      _wallet(
        pockets: const [
          SetupPocket(id: 'p1', name: 'Harian', amountMinor: 1250000),
          SetupPocket(id: 'p2', name: 'Tabungan', amountMinor: 1000000),
        ],
      ),
    );
    expect(draft.leaves.map((l) => l.id), ['p1', 'p2']);
    expect(draft.pocketGap('w1'), 1000000);
    expect(draft.pocketsBalanced, isFalse);

    draft = draft.saveWallet(
      _wallet(
        pockets: const [
          SetupPocket(id: 'p1', name: 'Harian', amountMinor: 1250000),
          SetupPocket(id: 'p2', name: 'Tabungan', amountMinor: 2000000),
        ],
      ),
    );
    expect(draft.pocketsBalanced, isTrue);
    expect(draft.accountCount, 3);
  });

  test('only removing a wallet drops its budgets', () {
    final draft = const SetupDraft()
        .saveWallet(_wallet())
        .saveBudget(_budget('w1', 620000));

    expect(draft.saveWallet(_wallet(balance: 100)).budgetsFit, isFalse);
    expect(draft.saveWallet(_wallet(budgeted: false)).activeBudgets, isEmpty);
    expect(draft.saveWallet(_wallet(budgeted: false)).budgets, hasLength(1));
    expect(draft.removeWallet('w1').budgets, isEmpty);
  });

  test('Budgets use the currency of the Wallets, or the pick of two', () {
    expect(const SetupDraft().currency, 'IDR');
    final dollars = _wallet(currency: 'USD');
    var draft = const SetupDraft().saveWallet(dollars);
    expect(draft.currency, 'USD');
    expect(draft.isBudgeted(draft.wallets.single), isTrue);

    draft = draft.saveWallet(_wallet(id: 'w2')).saveBudget(_budget('w2', 100));
    expect(draft.currency, 'IDR');
    expect(draft.isBudgeted(dollars), isFalse);

    draft = draft.withBaseCurrency('USD');
    expect(draft.isBudgeted(dollars), isTrue);
    expect(draft.activeBudgets, isEmpty);
    // The pick stops counting with the second currency.
    expect(draft.removeWallet('w1').currency, 'IDR');
  });

  test('tracking wallets are leaves without budgets', () {
    final draft = const SetupDraft().saveWallet(
      _wallet(currency: 'USD', budgeted: false, balance: 4000),
    );

    expect(draft.budgetLeaves, isEmpty);
    expect(draft.totalMinor('USD'), 4000);
  });

  test('a Wants Budget stays Wants when its Pocket goes and it merges', () {
    SetupWallet split(List<String> ids) => _wallet(
      pockets: [
        for (final id in ids)
          SetupPocket(id: id, name: id, amountMinor: 1000000),
      ],
      balance: ids.length * 1000000,
    );
    final fun = SetupBudget(
      id: 'b2',
      leafId: 'p1',
      name: 'Hiburan',
      kind: BudgetKind.limit,
      amountMinor: 1000,
      wants: true,
    );
    final draft = const SetupDraft()
        .saveWallet(split(['p1', 'p2']))
        .saveBudget(fun)
        .saveBudget(
          SetupBudget(
            id: 'b3',
            leafId: 'p2',
            name: 'hiburan',
            kind: BudgetKind.limit,
            amountMinor: 2000,
          ),
        )
        .saveWallet(split(['p3']));

    expect(draft.budgets.single.wants, isTrue);
    expect(draft.budgets.single.amountMinor, 3000);
  });
}
