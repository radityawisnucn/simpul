import 'package:simpul/features/wealth/domain/asset.dart';

import 'money_fixtures.dart';

/// An asset as `GET /assets` sends it. Prices are decimal strings.
Map<String, Object?> apiAssetJson(
  String id,
  String klass, {
  String name = 'Bank Central Asia',
  String? symbol = 'BBCA',
  String quantity = '200',
  String? avg = '9400',
  String price = '9700',
  String currency = 'IDR',
  String? maturity,
  String? rate,
  int version = 1,
  int value = 1940000,
  int? cost = 1880000,
  int? pnl = 60000,
  String? pnlPct = '3.2',
}) => {
  'id': id,
  'assetClass': klass,
  'name': name,
  'symbol': symbol,
  'quantity': quantity,
  'avgBuyPrice': avg,
  'currentPrice': price,
  'quoteCurrency': currency,
  'maturityDate': maturity,
  'interestRatePct': rate,
  'note': null,
  'priceUpdatedAt': '2026-12-07T03:00:00Z',
  'isArchived': false,
  'version': version,
  'createdAt': '2026-12-01T03:00:00Z',
  'value': money(value, currency),
  'cost': cost == null ? null : money(cost, currency),
  'followsMarket': false,
  'unrealizedPnl': pnl == null ? null : money(pnl, currency),
  'unrealizedPnlPct': pnlPct,
};

Map<String, Object?> apiAssetListJson(List<Map<String, Object?>> assets) => {
  'groups': [
    for (final klass in {for (final a in assets) a['assetClass']})
      {
        'assetClass': klass,
        'assets': [
          for (final a in assets)
            if (a['assetClass'] == klass) a,
        ],
      },
  ],
};

/// `GET /wealth/summary`. [fx] null means nothing needed a rate.
Map<String, Object?> apiSummaryJson({
  String currency = 'IDR',
  int accounts = 5600000,
  int investments = 16240000,
  int debts = 0,
  int net = 21840000,
  int? pnl = 485000,
  String? pnlPct = '3.1',
  List<Map<String, Object?>> assets = const [],
  Map<String, Object?>? fx = const {
    'rate': '16250',
    'rateDate': '2026-12-07',
    'rateFetchedAt': '2026-12-07T01:00:00Z',
    'stale': false,
  },
}) => {
  'displayCurrency': currency,
  'accountsTotal': money(accounts, currency),
  'totalInvestments': money(investments, currency),
  'debts': money(debts, currency),
  'netWorth': money(net, currency),
  'allocation': <Object?>[],
  'unrealizedPnl': pnl == null
      ? null
      : {'amount': money(pnl, currency), 'pct': pnlPct},
  'assets': assets,
  'fx': fx,
};

Map<String, Object?> apiSummaryAssetJson(
  String id,
  String klass,
  int value, {
  String currency = 'IDR',
  int? pnl,
  String? pnlPct,
}) => {
  'id': id,
  'assetClass': klass,
  'name': id,
  'symbol': null,
  'quoteCurrency': currency,
  'value': money(value, currency),
  'unrealizedPnl': pnl == null ? null : money(pnl, currency),
  'unrealizedPnlPct': pnlPct,
};

/// A domain asset for fakes and screens.
Asset assetFixture(
  String id, {
  AssetClass klass = AssetClass.stock,
  String name = 'Bank Central Asia',
  String? symbol = 'BBCA',
  String quantity = '200',
  String? avg = '9400',
  String price = '9700',
  String currency = 'IDR',
  int version = 1,
  int value = 1940000,
  int? cost = 1880000,
  int? pnl = 60000,
  String? pnlPct = '3.2',
  DateTime? maturity,
  String? rate,
}) => Asset(
  id: id,
  version: version,
  klass: klass,
  name: name,
  symbol: symbol,
  quantity: quantity,
  avgBuyPrice: avg,
  currentPrice: price,
  currency: currency,
  maturityDate: maturity,
  interestRatePct: rate,
  priceUpdatedAt: DateTime(2026, 12, 7),
  valueMinor: value,
  costMinor: cost,
  pnlMinor: pnl,
  pnlPct: pnlPct,
);
