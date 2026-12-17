import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/presentation/session_controller.dart';
import '../../money_view/money_view_provider.dart';
import '../domain/asset.dart';

/// Today, replaceable in tests.
final wealthClockProvider = Provider<DateTime Function()>(
  (ref) => DateTime.now,
);

/// The data of mockups S50 and S55, for a demo.
final sampleAssets = [
  Asset(
    id: 'stock',
    name: 'Bank Central Asia',
    symbol: 'BBCA',
    klass: AssetClass.stock,
    // 2 lot of 100 shares.
    quantityMilli: 200000,
    avgPriceMinor: 9400,
    currentPriceMinor: 9700,
    priceDate: DateTime(2026, 12, 7),
  ),
  Asset(
    id: 'gold',
    name: 'Emas',
    klass: AssetClass.gold,
    quantityMilli: 5000,
    avgPriceMinor: 1365000,
    currentPriceMinor: 1450000,
    priceDate: DateTime(2026, 12, 1),
  ),
  Asset(
    id: 'deposit',
    name: 'Deposito Jago',
    klass: AssetClass.deposit,
    quantityMilli: 1000,
    avgPriceMinor: 7050000,
    currentPriceMinor: 7050000,
    priceDate: DateTime(2026, 12, 1),
    rateBp: 400,
    maturesOn: DateTime(2027, 3, 12),
  ),
];

/// Holdings kept in memory until the wealth endpoint exists (TKT-20): a demo
/// on sample data sees the sample, everyone else starts empty. Another user
/// starts over.
class AssetsController extends Notifier<List<Asset>> {
  var _seq = 0;

  @override
  List<Asset> build() {
    ref.watch(sessionControllerProvider.select((s) => s.value?.id));
    _seq = 0;
    return ref.watch(sampleDataProvider) ? sampleAssets : const [];
  }

  String newId() => 'asset-${_seq++}';

  void add(Asset asset) => state = [...state, asset];
}

final assetsProvider = NotifierProvider<AssetsController, List<Asset>>(
  AssetsController.new,
);

final wealthSummaryProvider = Provider<WealthSummary>(
  (ref) => wealthOf(ref.watch(moneyViewProvider), ref.watch(assetsProvider)),
);

/// The reference rate. Until the rates endpoint exists only a demo has one.
final fxRateProvider = Provider<FxRate?>(
  (ref) => ref.watch(sampleDataProvider)
      ? FxRate(idrPerUsd: 16250, asOf: DateTime(2026, 12, 7))
      : null,
);
