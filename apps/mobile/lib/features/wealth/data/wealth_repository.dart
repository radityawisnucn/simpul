import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:simpul_api/simpul_api.dart' as api;

import '../../../core/api_client.dart';
import '../domain/asset.dart';
import 'wealth_mapper.dart';

/// Both assets after a swap; [from] is null when it was used up and archived.
typedef AssetSwapped = ({Asset? from, Asset to});

/// The wealth screens depend on this only. Failures are the generated
/// client's `DioException`; read them with `problemCode` and `fieldErrors`:
/// `VERSION_CONFLICT`, `ARCHIVED`, `LIMIT_REACHED`, `FX_UNAVAILABLE`.
abstract interface class WealthRepository {
  /// Active assets, grouped by class on the server and flattened here.
  Future<List<Asset>> list();

  Future<Asset> create(AssetInput input);

  /// [version] is the one the user saw; a stale one is a 409.
  Future<Asset> update(String id, int version, AssetPatch patch);

  Future<void> archive(String id);

  /// Takes [out] units from one asset and adds [arrives] to the other, both as
  /// the user saw them; a stale one is a 409. Quantities are shares for a stock.
  Future<AssetSwapped> swap(
    Asset from,
    Asset to, {
    required String out,
    required String arrives,
  });

  /// Takes [quantity] units off [asset] and puts [amountMinor], what was
  /// received, into an account. Null when that used it up and archived it.
  Future<Asset?> sell(
    Asset asset, {
    required String quantity,
    required String accountId,
    required int amountMinor,
    required String idempotencyKey,
  });

  /// Every figure in [displayCurrency] ('IDR' or 'USD').
  Future<WealthSummary> summary(String displayCurrency);
}

class ApiWealthRepository implements WealthRepository {
  ApiWealthRepository(this._api);

  // The shared dio sends X-Client on every call, so `xClient` stays unset.
  final api.SimpulApi _api;

  api.WealthApi get _wealth => _api.getWealthApi();

  @override
  Future<List<Asset>> list() async {
    final response = await _wealth.listAssets();
    return [
      for (final g in response.data!.groups)
        for (final a in g.assets) assetOf(a),
    ];
  }

  @override
  Future<Asset> create(AssetInput i) async {
    final response = await _wealth.createAsset(
      assetCreate: api.AssetCreate(
        (b) => b
          ..assetClass = apiClassOf(i.klass)
          ..name = i.name
          ..symbol = i.symbol
          ..quantity = i.quantity
          ..avgBuyPrice = i.avgBuyPrice
          ..currentPrice = i.currentPrice
          ..quoteCurrency = api.Currency.valueOf(i.currency)
          ..maturityDate = _date(i.maturityDate)
          ..interestRatePct = i.interestRatePct
          ..note = i.note
          ..followsMarket = i.followsMarket ? true : null,
      ),
    );
    return assetOf(response.data!);
  }

  @override
  Future<Asset> update(String id, int version, AssetPatch p) async {
    final response = await _wealth.updateAsset(
      id: id,
      assetUpdate: api.AssetUpdate(
        (b) => b
          ..version = version
          ..name = p.name
          ..symbol = p.symbol
          ..quantity = p.quantity
          ..avgBuyPrice = p.avgBuyPrice
          ..currentPrice = p.currentPrice
          ..maturityDate = _date(p.maturityDate)
          ..interestRatePct = p.interestRatePct
          ..note = p.note
          ..followsMarket = p.followsMarket,
      ),
    );
    return assetOf(response.data!);
  }

  @override
  Future<void> archive(String id) async {
    await _wealth.archiveAsset(id: id);
  }

  @override
  Future<AssetSwapped> swap(
    Asset from,
    Asset to, {
    required String out,
    required String arrives,
  }) async {
    final r = (await _wealth.swapAssets(
      assetSwap: api.AssetSwap(
        (b) => b
          ..fromId = from.id
          ..fromVersion = from.version
          ..fromQuantity = out
          ..toId = to.id
          ..toVersion = to.version
          ..toQuantity = arrives,
      ),
    )).data!;
    return (
      from: r.from.isArchived ? null : assetOf(r.from),
      to: assetOf(r.to),
    );
  }

  @override
  Future<Asset?> sell(
    Asset asset, {
    required String quantity,
    required String accountId,
    required int amountMinor,
    required String idempotencyKey,
  }) async {
    final r = (await _wealth.sellAsset(
      id: asset.id,
      idempotencyKey: idempotencyKey,
      assetSell: api.AssetSell(
        (b) => b
          ..version = asset.version
          ..quantity = quantity
          ..accountId = accountId
          ..amountMinor = amountMinor,
      ),
    )).data!;
    return r.asset.isArchived ? null : assetOf(r.asset);
  }

  @override
  Future<WealthSummary> summary(String displayCurrency) async {
    final response = await _wealth.getWealthSummary(
      displayCurrency: api.Currency.valueOf(displayCurrency),
    );
    return summaryOf(response.data!);
  }
}

api.Date? _date(DateTime? d) =>
    d == null ? null : api.Date(d.year, d.month, d.day);

/// The server's repository. Widget tests override this one; the sample data
/// swaps it out one level up (`wealthRepositoryProvider`).
final wealthApiRepositoryProvider = Provider<WealthRepository>(
  (ref) => ApiWealthRepository(ref.watch(simpulApiProvider)),
);
