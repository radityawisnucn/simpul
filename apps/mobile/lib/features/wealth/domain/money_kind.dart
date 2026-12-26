import '../../fx/domain/fx_math.dart';
import '../../money_view/money_view.dart';
import '../../setup/domain/institutions.dart';
import '../../setup/domain/setup_draft.dart' show WalletType;
import 'asset.dart';

/// What a user's worth is made of, as Wallet and net worth can show or leave
/// out (ADR-0039).
enum MoneyKind {
  bank,
  ewallet,
  cash,
  stock,
  crypto,
  fund,
  gold,
  deposit,
  debt;

  bool get isWallet => index <= cash.index;
}

MoneyKind kindOfWallet(WalletView w) =>
    switch (institutionFor(w.institutionCode).type) {
      WalletType.bank => MoneyKind.bank,
      WalletType.ewallet => MoneyKind.ewallet,
      WalletType.cash => MoneyKind.cash,
    };

MoneyKind kindOfClass(AssetClass c) => switch (c) {
  AssetClass.stock => MoneyKind.stock,
  AssetClass.crypto => MoneyKind.crypto,
  AssetClass.fund => MoneyKind.fund,
  AssetClass.gold => MoneyKind.gold,
  AssetClass.deposit => MoneyKind.deposit,
  AssetClass.debt => MoneyKind.debt,
};

/// The kinds the user holds, in display order.
Set<MoneyKind> heldKinds(List<WalletView> wallets, List<Asset> assets) {
  final held = {
    for (final w in wallets) kindOfWallet(w),
    for (final a in assets) kindOfClass(a.klass),
  };
  return {
    for (final k in MoneyKind.values)
      if (held.contains(k)) k,
  };
}

/// What each kind adds up to in [summary]'s currency. Null when a Wallet needs
/// a rate that is not there: a figure without it would be wrong.
Map<MoneyKind, int>? kindTotals(
  List<WalletView> wallets,
  List<Asset> assets,
  WealthSummary summary,
  String? rate,
) {
  final out = <MoneyKind, int>{};
  void add(MoneyKind k, int minor) =>
      out.update(k, (sum) => sum + minor, ifAbsent: () => minor);
  for (final w in wallets) {
    if (w.currency != summary.currency && rate == null) return null;
    add(
      kindOfWallet(w),
      w.currency == summary.currency
          ? w.balanceMinor
          : convertMinor(
              w.balanceMinor,
              from: w.currency,
              to: summary.currency,
              rate: rate!,
            ),
    );
  }
  for (final a in assets) {
    final value = summary.valueById[a.id];
    if (value == null) return null;
    add(kindOfClass(a.klass), value);
  }
  return out;
}

/// Net worth without the [hidden] kinds. The server's figure is the base, so
/// with nothing hidden it is exactly that.
int netWithout(int net, Map<MoneyKind, int> totals, Set<MoneyKind> hidden) =>
    hidden.fold(
      net,
      (sum, k) =>
          k == MoneyKind.debt ? sum + (totals[k] ?? 0) : sum - (totals[k] ?? 0),
    );
