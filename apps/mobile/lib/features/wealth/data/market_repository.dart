import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:simpul_api/simpul_api.dart' as api;

import '../../../core/api_client.dart';
import '../domain/asset.dart';

/// The price of one coin, or of a gram of gold, in both currencies.
typedef MarketPrice = ({
  String usd,
  String idr,
  String source,
  DateTime fetchedAt,
});

extension MarketPriceIn on MarketPrice {
  String inCurrency(String currency) => currency == 'USD' ? usd : idr;
}

/// Prices the server follows (ADR-0073). It takes no session, so setup can ask.
abstract interface class MarketRepository {
  /// Null when there is no price: unknown there, the source or the network is
  /// down. The user then types one.
  Future<MarketPrice?> price(AssetClass klass, String symbol);
}

class ApiMarketRepository implements MarketRepository {
  ApiMarketRepository(this._api);

  final api.SimpulApi _api;

  @override
  Future<MarketPrice?> price(AssetClass klass, String symbol) async {
    try {
      final p = (await _api.getWealthApi().getMarketPrice(
        assetClass: klass == AssetClass.gold ? 'GOLD' : 'CRYPTO',
        symbol: symbol,
      )).data!;
      return (
        usd: p.usd,
        idr: p.idr,
        source: p.source_,
        fetchedAt: p.fetchedAt.toLocal(),
      );
    } on DioException {
      return null;
    }
  }
}

final marketRepositoryProvider = Provider<MarketRepository>(
  (ref) => ApiMarketRepository(ref.watch(simpulApiProvider)),
);

final marketPriceProvider = FutureProvider.autoDispose
    .family<MarketPrice?, (AssetClass, String)>(
      (ref, of) => ref.watch(marketRepositoryProvider).price(of.$1, of.$2),
      retry: (_, _) => null,
    );
