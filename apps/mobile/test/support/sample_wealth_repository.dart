import 'package:dio/dio.dart';

import 'package:simpul/features/wealth/data/wealth_repository.dart';
import 'package:simpul/features/wealth/domain/asset.dart';
import 'package:simpul/features/wealth/domain/decimal.dart';

/// The data of mockups S50 and S55, for a demo on sample data.
final sampleAssets = [
  _make(
    id: 'stock',
    version: 1,
    klass: AssetClass.stock,
    name: 'Bank Central Asia',
    symbol: 'BBCA',
    // 2 lot of 100 shares.
    quantity: '200',
    avg: '9400',
    price: '9700',
    priceDate: DateTime(2026, 12, 7),
  ),
  _make(
    id: 'gold',
    version: 1,
    klass: AssetClass.gold,
    name: 'Emas',
    quantity: '5',
    avg: '1365000',
    price: '1450000',
    priceDate: DateTime(2026, 12, 1),
  ),
  _make(
    id: 'deposit',
    version: 1,
    klass: AssetClass.deposit,
    name: 'Deposito Jago',
    quantity: '1',
    avg: '7050000',
    price: '7050000',
    priceDate: DateTime(2026, 12, 1),
    rate: '4',
    maturity: DateTime(2027, 3, 12),
  ),
];

/// Values an asset the way the server does (BR-30).
Asset _make({
  required String id,
  required int version,
  required AssetClass klass,
  required String name,
  String? symbol,
  required String quantity,
  String? avg,
  required String price,
  String currency = 'IDR',
  DateTime? maturity,
  String? rate,
  String? note,
  required DateTime priceDate,
}) {
  final e = exponentOf(currency);
  final value = valueMinor(quantity, price, e);
  final cost = avg == null ? null : valueMinor(quantity, avg, e);
  final pnl = cost == null || klass == AssetClass.debt ? null : value - cost;
  final tenths = pnl == null ? null : pctTenths(pnl, cost!);
  return Asset(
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
    note: note,
    priceUpdatedAt: priceDate,
    valueMinor: value,
    costMinor: cost,
    pnlMinor: pnl,
    pnlPct: tenths == null ? null : tenthsText(tenths),
  );
}

DioException _problem(int status, String code) {
  final request = RequestOptions(path: '/assets');
  return DioException.badResponse(
    statusCode: status,
    requestOptions: request,
    response: Response(
      requestOptions: request,
      statusCode: status,
      data: {'status': status, 'code': code},
    ),
  );
}

/// In memory, answering like the API for the cases the screens reach.
///
/// shortcut: no 50-asset limit and always an FX stamp (the server sends none
/// when nothing was converted).
class SampleWealthRepository implements WealthRepository {
  SampleWealthRepository({
    required List<Asset> seed,
    required this.rate,
    required this.now,
    required this.wallets,
  }) : _assets = [...seed];

  final FxRate rate;
  final DateTime Function() now;

  /// The Wallets' total in their currency.
  final ({String currency, int totalMinor}) Function() wallets;
  final List<Asset> _assets;
  var _seq = 0;

  @override
  Future<List<Asset>> list() async => [..._assets];

  @override
  Future<Asset> create(AssetInput i) async {
    final deposit = i.klass == AssetClass.deposit || i.klass == AssetClass.debt;
    final a = _make(
      id: 'asset-${_seq++}',
      version: 1,
      klass: i.klass,
      name: i.name,
      symbol: i.symbol,
      quantity: deposit ? '1' : i.quantity!,
      avg: i.avgBuyPrice,
      price: i.currentPrice,
      currency: i.currency,
      maturity: i.maturityDate,
      rate: i.interestRatePct,
      note: i.note,
      priceDate: now(),
    );
    _assets.add(a);
    return a;
  }

  @override
  Future<Asset> update(String id, int version, AssetPatch p) async {
    final at = _assets.indexWhere((a) => a.id == id);
    if (at < 0) throw _problem(404, 'NOT_FOUND');
    final a = _assets[at];
    if (a.version != version) throw _problem(409, 'VERSION_CONFLICT');
    String? clear(String? patch, String? old) =>
        patch == null ? old : (patch.isEmpty ? null : patch);
    final updated = _make(
      id: id,
      version: version + 1,
      klass: a.klass,
      name: p.name ?? a.name,
      symbol: clear(p.symbol, a.symbol),
      quantity: p.quantity ?? a.quantity,
      avg: clear(p.avgBuyPrice, a.avgBuyPrice),
      price: p.currentPrice ?? a.currentPrice,
      currency: a.currency,
      maturity: p.maturityDate ?? a.maturityDate,
      rate: clear(p.interestRatePct, a.interestRatePct),
      note: clear(p.note, a.note),
      priceDate: p.currentPrice == null ? a.priceUpdatedAt : now(),
    );
    _assets[at] = updated;
    return updated;
  }

  @override
  Future<void> archive(String id) async {
    if (!_assets.any((a) => a.id == id)) throw _problem(404, 'NOT_FOUND');
    _assets.removeWhere((a) => a.id == id);
  }

  /// The average price of the target stays: the sample has no weighted one.
  @override
  Future<AssetSwapped> swap(
    Asset from,
    Asset to, {
    required String out,
    required String arrives,
  }) async {
    final left = subtractDecimal(from.quantity, out);
    final to2 = await update(
      to.id,
      to.version,
      AssetPatch(quantity: addDecimal(to.quantity, arrives)),
    );
    if (left == '0') {
      await archive(from.id);
      return (from: null, to: to2);
    }
    return (
      from: await update(from.id, from.version, AssetPatch(quantity: left)),
      to: to2,
    );
  }

  /// The sample's Wallets are not on the server, so the app offers no sale.
  @override
  Future<Asset?> sell(
    Asset asset, {
    required String quantity,
    required String accountId,
    required int amountMinor,
    required String idempotencyKey,
  }) async => throw _problem(403, 'NOT_ALLOWED');

  @override
  Future<WealthSummary> summary(String displayCurrency) async {
    int to(int minor, String from) =>
        rate.convert(minor, from: from, to: displayCurrency);
    final w = wallets();
    final byId = {for (final a in _assets) a.id: to(a.valueMinor, a.currency)};
    var investments = 0, debts = 0, pnl = 0, cost = 0;
    var hasPnl = false;
    for (final a in _assets) {
      if (a.klass == AssetClass.debt) {
        debts += byId[a.id]!;
        continue;
      }
      investments += byId[a.id]!;
      if (a.pnlMinor != null) {
        hasPnl = true;
        pnl += to(a.pnlMinor!, a.currency);
        cost += to(a.costMinor!, a.currency);
      }
    }
    final accounts = to(w.totalMinor, w.currency);
    final tenths = hasPnl ? pctTenths(pnl, cost) : null;
    return WealthSummary(
      currency: displayCurrency,
      accountsMinor: accounts,
      investmentsMinor: investments,
      debtsMinor: debts,
      netMinor: accounts + investments - debts,
      pnlMinor: hasPnl ? pnl : null,
      pnlPct: tenths == null ? null : tenthsText(tenths),
      valueById: byId,
      fx: FxStamp(rate: '${rate.idrPerUsd}', rateDate: rate.asOf, stale: false),
    );
  }
}

int _divRound(int n, int d) => ((n.abs() * 2 + d) ~/ (2 * d)) * n.sign;

/// The USD/IDR rate: rupiah per dollar, a whole number.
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
