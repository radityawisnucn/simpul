import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/features/money_view/journal.dart';
import 'package:simpul/features/money_view/money_view.dart';

// Jago has Pockets, BCA has none, Tunai only tracks.
const _makan = BudgetView(
  name: 'Makan',
  remainingMinor: 600000,
  limitMinor: 900000,
);
const _view = MoneyView(
  currency: 'IDR',
  freeFundsMinor: 1400000,
  safePerDayMinor: 100000,
  budgets: [_makan],
  wallets: [
    WalletView(
      id: 'jago',
      institutionCode: 'jago',
      institutionName: 'Jago',
      name: 'Utama',
      currency: 'IDR',
      budgeted: true,
      balanceMinor: 1500000,
      freeFundsMinor: 0,
      pockets: [
        PocketView(
          name: 'Harian',
          balanceMinor: 1000000,
          freeFundsMinor: 400000,
          budgets: [_makan],
        ),
        PocketView(
          name: 'Simpan',
          balanceMinor: 500000,
          freeFundsMinor: 500000,
        ),
      ],
    ),
    WalletView(
      id: 'bca',
      institutionCode: 'bca',
      institutionName: 'BCA',
      name: 'Gaji',
      currency: 'IDR',
      budgeted: true,
      balanceMinor: 500000,
      freeFundsMinor: 500000,
    ),
    WalletView(
      id: 'cash',
      institutionCode: 'cash',
      institutionName: 'Tunai',
      name: 'Dompet',
      currency: 'IDR',
      budgeted: false,
      balanceMinor: 200000,
      freeFundsMinor: 0,
    ),
    WalletView(
      id: 'usd',
      institutionCode: 'jenius',
      institutionName: 'Jenius',
      name: 'Dolar',
      currency: 'USD',
      budgeted: false,
      balanceMinor: 1000,
      freeFundsMinor: 0,
    ),
  ],
);

const _harianMakan = (walletId: 'jago', pocket: 'Harian', budget: 'Makan');
const _harianFree = (walletId: 'jago', pocket: 'Harian', budget: null);
const _bca = (walletId: 'bca', pocket: null, budget: null);
const _cash = (walletId: 'cash', pocket: null, budget: null);
const _usd = (walletId: 'usd', pocket: null, budget: null);

Entry _entry({Place? from, Place? to, int amount = 100000, int? amountIn}) =>
    Entry(
      amountInMinor: amountIn,
      from: from,
      to: to,
      amountMinor: amount,
      title: 'Kopi',
      detail: 'Jago · Makan',
    );

void main() {
  _byIdTests();
  test('spending lowers the Pocket, its Wallet and the Budget', () {
    final after = applyEntry(_view, _entry(from: _harianMakan));
    final jago = after.wallets.first;

    expect(jago.balanceMinor, 1400000);
    expect(jago.pockets.first.balanceMinor, 900000);
    expect(jago.pockets.first.budgets.single.remainingMinor, 500000);
    expect(after.budgets.single.remainingMinor, 500000);
    expect(after.spentMinor, 100000);
    expect(after.freeFundsMinor, 1400000);
    // Dana Bebas did not move, so the daily figure still holds.
    expect(after.safePerDayMinor, 100000);
    expect(after.transactions.single.amountMinor, -100000);
  });

  group('an entry that opens a Budget', () {
    const goal = BudgetView(
      name: 'Dana Darurat',
      remainingMinor: 0,
      limitMinor: 6000000,
      target: true,
    );
    const goalPlace = (walletId: 'bca', pocket: null, budget: 'Dana Darurat');
    Entry fund(int amount) => Entry(
      from: _bca,
      to: goalPlace,
      amountMinor: amount,
      title: 'Dana Bebas',
      detail: 'Dana Darurat',
      opens: goal,
    );

    test('adds it to the account and funds it from Dana Bebas', () {
      final after = applyEntry(_view, fund(200000));

      final bca = after.wallets[1];
      expect(bca.budgets.single.name, 'Dana Darurat');
      expect(bca.budgets.single.remainingMinor, 200000);
      expect(bca.freeFundsMinor, 300000);
      expect(after.freeFundsMinor, 1200000);
      expect(
        [for (final b in after.budgets) b.name],
        ['Makan', 'Dana Darurat'],
      );
    });

    test('opening it twice adds it once', () {
      final after = applyEntry(applyEntry(_view, fund(200000)), fund(100000));

      expect(after.wallets[1].budgets, hasLength(1));
      expect(after.wallets[1].budgets.single.remainingMinor, 300000);
      expect(
        after.budgets.where((b) => b.name == 'Dana Darurat'),
        hasLength(1),
      );
    });

    test('a refused entry opens nothing', () {
      final after = applyEntry(_view, fund(0));

      expect(after.wallets[1].budgets, isEmpty);
    });
  });

  test('income lands in Dana Bebas and drops the stale daily figure', () {
    final after = applyEntry(_view, _entry(to: _bca));

    expect(after.wallets[1].balanceMinor, 600000);
    expect(after.wallets[1].freeFundsMinor, 600000);
    expect(after.freeFundsMinor, 1500000);
    expect(after.incomeMinor, 100000);
    expect(after.spentMinor, 0);
    expect(after.safePerDayMinor, isNull);
    expect(after.transactions.single.amountMinor, 100000);
  });

  test('a transfer is neither spending nor income', () {
    final after = applyEntry(_view, _entry(from: _harianFree, to: _bca));

    expect(after.totalMinor, _view.totalMinor);
    expect(after.wallets.first.balanceMinor, 1400000);
    expect(after.wallets[1].balanceMinor, 600000);
    expect(after.spentMinor, 0);
    expect(after.incomeMinor, 0);
    expect(after.transactions.single.transfer, isTrue);
  });

  test('moving between a Budget and Dana Bebas keeps the balance', () {
    final after = applyEntry(
      _view,
      _entry(from: _harianFree, to: _harianMakan),
    );

    expect(after.wallets.first.pockets.first.balanceMinor, 1000000);
    expect(after.wallets.first.pockets.first.freeFundsMinor, 300000);
    expect(after.budgets.single.remainingMinor, 700000);
  });

  test('a tracking Wallet only changes its balance', () {
    final after = applyEntry(_view, _entry(from: _cash));

    expect(after.wallets[2].balanceMinor, 100000);
    expect(after.wallets[2].freeFundsMinor, 0);
    expect(after.freeFundsMinor, 1400000);
    expect(after.spentMinor, 100000);
  });

  test('a Budget may go below zero, an account may not (BR-03)', () {
    final over = _entry(from: _harianMakan, amount: 700000);
    expect(checkEntry(_view, over), isNull);
    expect(applyEntry(_view, over).budgets.single.remainingMinor, -100000);

    expect(
      checkEntry(_view, _entry(from: _harianMakan, amount: 1000001)),
      EntryError.insufficient,
    );
  });

  test('rejects no amount, the same place and another currency', () {
    expect(checkEntry(_view, _entry(from: _bca, amount: 0)), EntryError.amount);
    expect(
      checkEntry(_view, _entry(from: _bca, to: _bca)),
      EntryError.samePlace,
    );
    expect(
      checkEntry(_view, _entry(from: _bca, to: _usd)),
      EntryError.currency,
    );
  });

  test('an FX transfer needs the amount that arrives', () {
    expect(
      checkEntry(_view, _entry(from: _bca, to: _usd, amountIn: 6000)),
      isNull,
    );
    expect(
      checkEntry(_view, _entry(from: _bca, to: _usd, amountIn: 0)),
      EntryError.currency,
    );
  });

  test('an FX transfer takes one amount out and puts the other in', () {
    final after = applyEntry(
      _view,
      _entry(from: _bca, to: _usd, amount: 100000, amountIn: 600),
    );

    expect(after.wallets[1].balanceMinor, 400000);
    expect(after.wallets[1].freeFundsMinor, 400000);
    expect(after.wallets[3].balanceMinor, 1600);
    // A move is not spending, and Dana Bebas of the base currency drops.
    expect(after.spentMinor, _view.spentMinor);
    expect(after.freeFundsMinor, _view.freeFundsMinor - 100000);
    expect(after.transactions.first.transfer, isTrue);
    expect(after.transactions.first.currency, 'IDR');
  });

  test('the account may not go below zero across currencies', () {
    expect(
      checkEntry(
        _view,
        _entry(from: _bca, to: _usd, amount: 500001, amountIn: 600),
      ),
      EntryError.insufficient,
    );
  });

  test('a Wallet with Pockets takes no posting itself', () {
    expect(
      checkEntry(
        _view,
        _entry(from: (walletId: 'jago', pocket: null, budget: null)),
      ),
      EntryError.place,
    );
  });
}

void _byIdTests() {
  // Two Pockets of one name and a Budget renamed on another device: only the
  // ids tell them apart.
  const view = MoneyView(
    currency: 'IDR',
    freeFundsMinor: 0,
    budgets: [],
    wallets: [
      WalletView(
        id: 'w1',
        institutionCode: 'jago',
        institutionName: 'Jago',
        name: 'Utama',
        currency: 'IDR',
        budgeted: true,
        balanceMinor: 300000,
        freeFundsMinor: 0,
        pockets: [
          PocketView(
            id: 'p1',
            name: 'Harian',
            balanceMinor: 100000,
            freeFundsMinor: 0,
            budgets: [
              BudgetView(
                id: 'e1',
                name: 'Makan',
                remainingMinor: 100000,
                limitMinor: 100000,
              ),
            ],
          ),
          PocketView(
            id: 'p2',
            name: 'Harian',
            balanceMinor: 200000,
            freeFundsMinor: 0,
            budgets: [
              BudgetView(
                id: 'e1',
                name: 'Makan',
                remainingMinor: 200000,
                limitMinor: 200000,
              ),
            ],
          ),
        ],
      ),
    ],
  );

  test('a place names its Pocket and Budget by id', () {
    final next = applyEntry(
      view,
      const Entry(
        from: (walletId: 'w1', pocket: 'p2', budget: 'e1'),
        amountMinor: 50000,
        title: 'Kopi',
        detail: '',
      ),
    );

    final [p1, p2] = next.wallets.single.pockets;
    expect(p1.balanceMinor, 100000);
    expect(p2.balanceMinor, 150000);
    expect(p2.budgets.single.remainingMinor, 150000);
    expect(next.transactions.single.budget, 'e1');
  });
}
