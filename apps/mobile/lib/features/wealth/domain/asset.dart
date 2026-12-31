/// Investments, debts and net worth (SCR-M24 to M26). Quantity and prices are
/// the API's decimal strings; value, cost and PnL are minor units the server
/// worked out (BR-30), so nothing here touches a float.
library;

import 'decimal.dart';

/// In the API's order, which is also the display order. A debt subtracts from
/// net worth (FR-WLT-05).
enum AssetClass { stock, crypto, fund, gold, deposit, debt }

/// An IDX stock is typed and shown in lots; the API counts shares
/// (FR-WLT-02). A stock in dollars trades by the share and has none.
/// 1 lot = 100 shares, which is a shift of the decimal point by this many.
const lotShift = 2;

bool inLots(AssetClass klass, String currency) =>
    klass == AssetClass.stock && currency == 'IDR';

/// Decimal digits of the minor unit: USD has cents, the rest has none.
int exponentOf(String currency) => currency == 'USD' ? 2 : 0;

/// One holding, in its quote currency.
class Asset {
  const Asset({
    required this.id,
    required this.version,
    required this.klass,
    required this.name,
    this.symbol,
    required this.quantity,
    this.avgBuyPrice,
    required this.currentPrice,
    required this.currency,
    this.maturityDate,
    this.interestRatePct,
    this.note,
    required this.priceUpdatedAt,
    required this.valueMinor,
    this.costMinor,
    this.pnlMinor,
    this.pnlPct,
    this.followsMarket = false,
  });

  /// The server keeps [currentPrice] up to date (ADR-0073).
  final bool followsMarket;
  final String id;

  /// Sent back on every update; a stale one is a 409.
  final int version;
  final AssetClass klass;
  final String name;
  final String? symbol;

  /// Units, or shares for a stock; 1 for a deposit and a debt.
  final String quantity;
  final String? avgBuyPrice;
  final String currentPrice;
  final String currency;
  final DateTime? maturityDate;

  /// Percent a year ("4.5"), information only.
  final String? interestRatePct;
  final String? note;

  /// When the current price was last filled in (FR-WLT-06).
  final DateTime priceUpdatedAt;

  final int valueMinor;

  /// Null without [avgBuyPrice].
  final int? costMinor;
  final int? pnlMinor;

  /// One decimal ("12.8"); null without a cost.
  final String? pnlPct;

  bool get hasUnitPrice =>
      klass != AssetClass.deposit && klass != AssetClass.debt;

  /// Lots for an IDX stock, the quantity as it is for the rest.
  String get shownQuantity =>
      inLots(klass, currency) ? shiftDecimal(quantity, -lotShift) : quantity;
}

/// What the create form sends. A null [quantity] is left out, which is 1 for a
/// deposit and a debt.
class AssetInput {
  const AssetInput({
    required this.klass,
    required this.name,
    this.symbol,
    this.quantity,
    this.avgBuyPrice,
    required this.currentPrice,
    required this.currency,
    this.maturityDate,
    this.interestRatePct,
    this.note,
    this.followsMarket = false,
  });

  final bool followsMarket;
  final AssetClass klass;
  final String name;
  final String? symbol;
  final String? quantity;
  final String? avgBuyPrice;
  final String currentPrice;
  final String currency;
  final DateTime? maturityDate;
  final String? interestRatePct;
  final String? note;
}

/// What the edit form sends: null keeps a field, an empty string clears
/// [symbol], [avgBuyPrice], [interestRatePct] and [note]. A maturity date can
/// change but not be cleared.
class AssetPatch {
  const AssetPatch({
    this.name,
    this.symbol,
    this.quantity,
    this.avgBuyPrice,
    this.currentPrice,
    this.maturityDate,
    this.interestRatePct,
    this.note,
    this.followsMarket,
  });

  final bool? followsMarket;
  final String? name;
  final String? symbol;
  final String? quantity;
  final String? avgBuyPrice;
  final String? currentPrice;
  final DateTime? maturityDate;
  final String? interestRatePct;
  final String? note;
}

/// The rate behind every converted figure (FR-FX-03, FR-FX-04).
class FxStamp {
  const FxStamp({
    required this.rate,
    required this.rateDate,
    required this.stale,
  });

  /// IDR per USD, a decimal string.
  final String rate;
  final DateTime rateDate;

  /// More than four days old.
  final bool stale;
}

/// `GET /wealth/summary`: every figure in [currency].
class WealthSummary {
  const WealthSummary({
    required this.currency,
    required this.accountsMinor,
    required this.investmentsMinor,
    required this.debtsMinor,
    required this.netMinor,
    this.pnlMinor,
    this.pnlPct,
    this.valueById = const {},
    this.fx,
  });

  final String currency;
  final int accountsMinor;

  /// Every asset except a debt.
  final int investmentsMinor;
  final int debtsMinor;
  final int netMinor;

  /// Null when no asset has a buy price.
  final int? pnlMinor;
  final String? pnlPct;

  /// Each asset's value in [currency], by asset id.
  final Map<String, int> valueById;

  /// Null when nothing needed a rate.
  final FxStamp? fx;
}

/// Classes in display order, each with its assets, biggest first by
/// [valueOf].
List<(AssetClass, List<Asset>)> groupAssets(
  List<Asset> assets,
  int Function(Asset) valueOf,
) => [
  for (final klass in AssetClass.values)
    if (assets.any((a) => a.klass == klass))
      (
        klass,
        [
          for (final a in assets)
            if (a.klass == klass) a,
        ]..sort((a, b) => valueOf(b).compareTo(valueOf(a))),
      ),
];

/// [part] of [whole] in tenths of a percent, rounded half up.
int shareTenths(int part, int whole) =>
    // BigInt: a month in rupiah times 1000 can pass 2^53 on web.
    ((BigInt.from(part) * BigInt.from(2000) + BigInt.from(whole)) ~/
            (BigInt.from(whole) * BigInt.two))
        .toInt();

/// "+3,2%": [tenths] is tenths of a percent, so it prints without floating point.
String formatPercent(int tenths, String locale, {bool signed = true}) {
  final mark = locale.startsWith('id') ? ',' : '.';
  final sign = tenths < 0
      ? '-'
      : tenths > 0 && signed
      ? '+'
      : '';
  final abs = tenths.abs();
  return '$sign${abs ~/ 10}$mark${abs % 10}%';
}

int _divRound(int n, int d) => ((n.abs() * 2 + d) ~/ (2 * d)) * n.sign;

/// The USD/IDR reference rate: rupiah per dollar, a whole number. Only the
/// sample data converts on the device; the server converts everything else.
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
