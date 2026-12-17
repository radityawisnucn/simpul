/// Investments and net worth (SCR-M24 to M26). Integers only: prices are
/// minor units per unit, quantities are milli-units (1 gram = 1000).
library;

import '../../money_view/money_view.dart';
import '../../setup/domain/money.dart';

enum AssetClass { stock, fund, gold, crypto, deposit }

/// One holding. A stock is counted in shares, so 2 lot of 100 is 200000
/// milli-shares; a deposit is one unit whose price is its value.
class Asset {
  const Asset({
    required this.id,
    required this.name,
    this.symbol,
    required this.klass,
    required this.quantityMilli,
    required this.avgPriceMinor,
    required this.currentPriceMinor,
    required this.priceDate,
    this.rateBp,
    this.maturesOn,
  });

  final String id;
  final String name;
  final String? symbol;
  final AssetClass klass;
  final int quantityMilli;
  final int avgPriceMinor;
  final int currentPriceMinor;

  /// The day the user last filled in the current price.
  final DateTime priceDate;

  /// Deposit interest per year in basis points (400 = 4,0%).
  final int? rateBp;
  final DateTime? maturesOn;

  int get valueMinor => scaleMilli(quantityMilli, currentPriceMinor);
  int get costMinor => scaleMilli(quantityMilli, avgPriceMinor);
  int get gainMinor => valueMinor - costMinor;

  /// Gain over cost in tenths of a percent, rounded half away from zero.
  int get gainPermille =>
      costMinor == 0 ? 0 : _divRound(gainMinor * 1000, costMinor);
}

int _divRound(int n, int d) => ((n.abs() * 2 + d) ~/ (2 * d)) * n.sign;

/// [milli] thousandths of a unit at [priceMinor] each, rounded half up.
int scaleMilli(int milli, int priceMinor) => (milli * priceMinor + 500) ~/ 1000;

/// False when the value would pass the app limit, which also keeps the
/// product far below the range where integers stay exact on the web.
bool valueFits(int quantityMilli, int priceMinor) =>
    priceMinor == 0 || quantityMilli <= maxAmountMinor * 1000 ~/ priceMinor;

/// Milli-units for what the user typed: "2", "2,5" or "0.25". A mark with one
/// to three digits after it is the decimal mark. Null when invalid.
int? parseMilli(String text) {
  final match = RegExp(r'^(\d*)(?:[.,](\d{1,3}))?$').firstMatch(text.trim());
  if (match == null) return null;
  final whole = match[1]!;
  if (whole.length > 12) return null;
  final fraction = (match[2] ?? '').padRight(3, '0');
  final value = int.parse('${whole.isEmpty ? '0' : whole}$fraction');
  return value > maxAmountMinor ? null : value;
}

/// "+3,2%": [permille] is tenths of a percent, so it prints without floating point.
String formatPercent(int permille, String locale, {bool signed = true}) {
  final mark = locale.startsWith('id') ? ',' : '.';
  final sign = permille < 0
      ? '-'
      : permille > 0 && signed
      ? '+'
      : '';
  final abs = permille.abs();
  return '$sign${abs ~/ 10}$mark${abs % 10}%';
}

/// "2" or "2,5": [milli] units without trailing zeros.
String formatMilli(int milli, String locale) {
  final fraction = (milli.abs() % 1000).toString().padLeft(3, '0');
  final trimmed = fraction.replaceFirst(RegExp(r'0+$'), '');
  final mark = locale.startsWith('id') ? ',' : '.';
  return '${milli < 0 ? '-' : ''}${milli.abs() ~/ 1000}'
      '${trimmed.isEmpty ? '' : '$mark$trimmed'}';
}

/// Classes in display order, each with its assets, biggest first.
List<(AssetClass, List<Asset>)> groupAssets(List<Asset> assets) => [
  for (final klass in AssetClass.values)
    if (assets.any((a) => a.klass == klass))
      (
        klass,
        [
          for (final a in assets)
            if (a.klass == klass) a,
        ]..sort((a, b) => b.valueMinor.compareTo(a.valueMinor)),
      ),
];

class WealthSummary {
  const WealthSummary({
    required this.walletsMinor,
    required this.investmentsMinor,
    required this.debtsMinor,
    required this.gainMinor,
  });

  final int walletsMinor;
  final int investmentsMinor;
  final int debtsMinor;

  /// Unrealised gain over every asset.
  final int gainMinor;

  int get netMinor => walletsMinor + investmentsMinor - debtsMinor;
}

/// Debts do not exist yet (no endpoint), so they are zero.
WealthSummary wealthOf(MoneyView view, List<Asset> assets) => WealthSummary(
  walletsMinor: view.totalMinor,
  investmentsMinor: assets.fold(0, (sum, a) => sum + a.valueMinor),
  debtsMinor: 0,
  gainMinor: assets.fold(0, (sum, a) => sum + a.gainMinor),
);

/// The USD/IDR reference rate: rupiah per dollar, a whole number.
class FxRate {
  const FxRate({required this.idrPerUsd, required this.asOf});

  final int idrPerUsd;
  final DateTime asOf;

  /// [minor] of one currency in the other (IDR has no decimals, USD has
  /// cents), rounded half away from zero. Other currencies stay as they are.
  int convert(int minor, {required String from, required String to}) {
    if (from == to) return minor;
    final up = from == 'IDR' && to == 'USD';
    if (!up && !(from == 'USD' && to == 'IDR')) return minor;
    if (up) return _divRound(minor * 100, idrPerUsd);
    // Split at the cents so the product stays below 2^53 on the web even at
    // the largest amount the app takes.
    final sign = minor < 0 ? -1 : 1;
    final whole = minor.abs() ~/ 100, cents = minor.abs() % 100;
    return sign * (whole * idrPerUsd + _divRound(cents * idrPerUsd, 100));
  }
}
