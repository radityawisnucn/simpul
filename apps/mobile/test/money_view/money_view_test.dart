import 'package:flutter_test/flutter_test.dart';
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

void main() {
  test('sample data adds up: a balance is Dana Bebas plus its budgets', () {
    int left(List<BudgetView> budgets) =>
        budgets.fold(0, (sum, b) => sum + b.remainingMinor);

    var free = 0;
    for (final w in sampleMoneyView.wallets) {
      for (final p in w.pockets) {
        expect(p.balanceMinor, p.freeFundsMinor + left(p.budgets));
        free += p.freeFundsMinor;
      }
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
      view.wallets.fold<int>(0, (sum, w) => sum + w.balanceMinor),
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
}
