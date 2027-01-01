import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/features/wealth/domain/asset.dart' show FxStamp;
import 'package:simpul/features/money_view/money_view.dart';
import 'package:simpul/features/setup/domain/setup_draft.dart';

const _draft = SetupDraft(
  wallets: [
    SetupWallet(
      id: 'w1',
      name: 'Utama',
      institutionCode: 'jago',
      institutionName: 'Jago',
      type: WalletType.bank,
      currency: 'IDR',
      budgeted: true,
      balanceMinor: 3250000,
      pockets: [
        SetupPocket(id: 'p1', name: 'Harian', amountMinor: 1250000),
        SetupPocket(id: 'p2', name: 'Tabungan', amountMinor: 2000000),
      ],
    ),
  ],
  budgets: [
    SetupBudget(
      id: 'b1',
      leafId: 'p1',
      name: 'Makan',
      kind: BudgetKind.limit,
      amountMinor: 620000,
    ),
  ],
);

const _idr = WalletView(
  id: 'a',
  institutionCode: 'jago',
  institutionName: 'Jago',
  name: 'Utama',
  currency: 'IDR',
  budgeted: true,
  balanceMinor: 1000000,
  freeFundsMinor: 0,
);
const _usd = WalletView(
  id: 'b',
  institutionCode: 'jenius',
  institutionName: 'Jenius',
  name: 'Dolar',
  currency: 'USD',
  budgeted: false,
  balanceMinor: 25000,
  freeFundsMinor: 0,
);
final _stamp = FxStamp(
  rate: '16250',
  rateDate: DateTime(2026, 12, 7),
  stale: false,
);

void main() {
  group('the total of every Wallet', () {
    test('converts a dollar Wallet at the stamp, each one rounded', () {
      final view = MoneyView(
        currency: 'IDR',
        wallets: const [_idr, _usd],
        budgets: const [],
        freeFundsMinor: 0,
        fx: _stamp,
      );

      expect(view.totalMinor, 1000000 + 4062500);
      expect(view.totalLeavesOutForeign, isFalse);
    });

    test('the server grand total wins', () {
      final view = MoneyView(
        currency: 'IDR',
        wallets: const [_idr, _usd],
        budgets: const [],
        freeFundsMinor: 0,
        fx: _stamp,
        convertedTotalMinor: 5000000,
      );

      expect(view.totalMinor, 5000000);
    });

    test('with no rate the dollar Wallet is left out, and it says so', () {
      const view = MoneyView(
        currency: 'IDR',
        wallets: [_idr, _usd],
        budgets: [],
        freeFundsMinor: 0,
      );

      expect(view.totalMinor, 1000000);
      expect(view.totalLeavesOutForeign, isTrue);
    });

    test('one currency needs no rate', () {
      const view = MoneyView(
        currency: 'IDR',
        wallets: [_idr],
        budgets: [],
        freeFundsMinor: 0,
      );

      expect(view.totalLeavesOutForeign, isFalse);
    });

    test('the count follows what the total adds up', () {
      const bare = MoneyView(
        currency: 'IDR',
        wallets: [_idr, _usd],
        budgets: [],
        freeFundsMinor: 0,
      );

      expect(bare.walletsInTotal, 1);
      expect(sampleMoneyView.walletsInTotal, 4);
    });

    test('the sample holds a Wallet in dollars at its own rate', () {
      expect(sampleMoneyView.fx, isNotNull);
      expect(sampleMoneyView.totalLeavesOutForeign, isFalse);
      expect(
        sampleMoneyView.wallets.where((w) => w.currency == 'USD'),
        isNotEmpty,
      );
    });
  });

  test('sample data adds up: a balance is Dana Bebas plus its budgets', () {
    int left(List<BudgetView> budgets) =>
        budgets.fold(0, (sum, b) => sum + b.remainingMinor);

    var free = 0;
    for (final w in sampleMoneyView.wallets) {
      for (final p in w.pockets) {
        expect(p.balanceMinor, p.freeFundsMinor + left(p.budgets));
        free += p.freeFundsMinor;
      }
      // A tracking Wallet holds no Budgets or Dana Bebas (BR-11).
      if (!w.budgeted) continue;
      if (w.pockets.isEmpty) {
        expect(
          w.balanceMinor,
          w.freeFundsMinor + left(w.budgets),
          reason: w.id,
        );
        free += w.freeFundsMinor;
      } else {
        expect(
          w.balanceMinor,
          w.pockets.fold(0, (sum, p) => sum + p.balanceMinor),
        );
      }
    }
    expect(sampleMoneyView.freeFundsMinor, free);
  });

  test('a finished setup shows its own money and no transactions yet', () {
    final view = MoneyView.fromDraft(_draft);

    expect(view.sample, isFalse);
    expect(view.totalMinor, 3250000);
    expect(view.freeFundsMinor, 2630000);
    expect(view.spentMinor, 0);
    expect(view.transactions, isEmpty);
    // Safe to spend per day comes from the API (BR-46), not from the app.
    expect(view.safePerDayMinor, isNull);
    expect(view.wallets.single.pockets.map((p) => p.name), [
      'Harian',
      'Tabungan',
    ]);
    expect(view.budgets.single.name, 'Makan');
    expect(view.budgets.single.remainingMinor, 620000);
  });

  test('sample data is marked as sample and adds up', () {
    final view = sampleMoneyView;

    expect(view.sample, isTrue);
    expect(
      view.totalMinor,
      view.wallets
              .where((w) => w.currency == view.currency)
              .fold<int>(0, (sum, w) => sum + w.balanceMinor) +
          4062500, // US\$250,00 at 16.250
    );
    for (final w in view.wallets.where((w) => w.pockets.isNotEmpty)) {
      expect(
        w.pockets.fold<int>(0, (sum, p) => sum + p.balanceMinor),
        w.balanceMinor,
        reason: w.name,
      );
    }
    expect(view.transactions, isNotEmpty);
  });

  test('BudgetView.copyWith changes only the amounts it is given', () {
    final b = BudgetView(
      id: 'e1',
      name: 'Makan',
      remainingMinor: 10,
      limitMinor: 100,
      target: true,
      targetDate: DateTime(2027, 1, 2),
      requiredPerPeriodMinor: 5,
      kind: 'SAVINGS',
      period: 'MONTHLY',
      defaultCategoryId: 'c1',
      icon: 'home',
      parts: const [(name: 'Tiket', amountMinor: 5, paid: true)],
    );
    final c = b.copyWith(remainingMinor: 0, limitMinor: 7);

    expect((c.remainingMinor, c.limitMinor), (0, 7));
    expect(
      (c.id, c.name, c.target, c.targetDate, c.requiredPerPeriodMinor),
      (b.id, b.name, b.target, b.targetDate, b.requiredPerPeriodMinor),
    );
    expect(
      (c.kind, c.period, c.defaultCategoryId),
      ('SAVINGS', 'MONTHLY', 'c1'),
    );
    expect((c.icon, c.parts), (b.icon, b.parts));
  });
}
