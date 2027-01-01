import 'package:simpul_api/simpul_api.dart' as api;

import '../domain/asset.dart';

const _classes = {
  api.AssetClass.STOCK: AssetClass.stock,
  api.AssetClass.CRYPTO: AssetClass.crypto,
  api.AssetClass.MUTUAL_FUND: AssetClass.fund,
  api.AssetClass.GOLD: AssetClass.gold,
  api.AssetClass.DEPOSIT: AssetClass.deposit,
  api.AssetClass.DEBT: AssetClass.debt,
};

api.AssetClass apiClassOf(AssetClass klass) =>
    _classes.entries.firstWhere((e) => e.value == klass).key;

DateTime _day(api.Date d) => DateTime(d.year, d.month, d.day);

Asset assetOf(api.Asset a) => Asset(
  id: a.id,
  version: a.version,
  klass: _classes[a.assetClass]!,
  name: a.name,
  symbol: a.symbol,
  quantity: a.quantity,
  avgBuyPrice: a.avgBuyPrice,
  currentPrice: a.currentPrice,
  currency: a.quoteCurrency.name,
  maturityDate: a.maturityDate == null ? null : _day(a.maturityDate!),
  interestRatePct: a.interestRatePct,
  note: a.note,
  priceUpdatedAt: a.priceUpdatedAt.toLocal(),
  valueMinor: a.value.amountMinor,
  costMinor: a.cost?.amountMinor,
  pnlMinor: a.unrealizedPnl?.amountMinor,
  pnlPct: a.unrealizedPnlPct,
  followsMarket: a.followsMarket,
);

WealthSummary summaryOf(api.WealthSummary s) => WealthSummary(
  currency: s.displayCurrency.name,
  accountsMinor: s.accountsTotal.amountMinor,
  investmentsMinor: s.totalInvestments.amountMinor,
  debtsMinor: s.debts.amountMinor,
  netMinor: s.netWorth.amountMinor,
  pnlMinor: s.unrealizedPnl?.amount.amountMinor,
  pnlPct: s.unrealizedPnl?.pct,
  valueById: {for (final a in s.assets) a.id: a.value.amountMinor},
  fx: s.fx == null
      ? null
      : FxStamp(
          rate: s.fx!.rate,
          rateDate: _day(s.fx!.rateDate),
          stale: s.fx!.stale,
        ),
);
