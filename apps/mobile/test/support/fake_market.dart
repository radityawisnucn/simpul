import 'package:simpul/features/wealth/data/market_repository.dart';
import 'package:simpul/features/wealth/domain/asset.dart';

/// Has a price only for the symbols in [prices].
class FakeMarket implements MarketRepository {
  FakeMarket([this.prices = const {}]);

  final Map<String, MarketPrice> prices;

  @override
  Future<MarketPrice?> price(AssetClass klass, String symbol) async =>
      prices[symbol];
}
