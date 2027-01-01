import 'dart:async';

import 'package:simpul/features/wealth/data/wealth_repository.dart';
import 'package:simpul/features/wealth/domain/asset.dart';

/// Answers from [assets] and [summaries] (by display currency); each call can
/// fail with [listError], [summaryError] or [writeError], and [gate] holds the
/// lists and summaries back. Writes are kept in [calls].
class FakeWealthRepository implements WealthRepository {
  FakeWealthRepository({
    this.assets = const [],
    Map<String, WealthSummary>? summaries,
  }) : summaries = summaries ?? {};

  List<Asset> assets;
  final Map<String, WealthSummary> summaries;

  Object? listError;
  Object? summaryError;

  /// Fails the summary of one display currency only.
  final summaryErrors = <String, Object>{};
  Object? writeError;
  Completer<void>? gate;

  var lists = 0;
  var summariesAsked = <String>[];
  final calls = <String>[];
  AssetInput? created;
  AssetPatch? patched;
  int? patchedVersion;

  @override
  Future<List<Asset>> list() async {
    lists++;
    await gate?.future;
    if (listError case final e?) throw e;
    return [...assets];
  }

  @override
  Future<WealthSummary> summary(String displayCurrency) async {
    summariesAsked.add(displayCurrency);
    await gate?.future;
    if ((summaryErrors[displayCurrency] ?? summaryError) case final e?) throw e;
    return summaries[displayCurrency] ?? emptySummary(displayCurrency);
  }

  @override
  Future<Asset> create(AssetInput input) async {
    calls.add('create');
    created = input;
    if (writeError case final e?) throw e;
    final made = Asset(
      id: 'new-${assets.length}',
      version: 1,
      klass: input.klass,
      name: input.name,
      symbol: input.symbol,
      quantity: input.quantity ?? '1',
      avgBuyPrice: input.avgBuyPrice,
      currentPrice: input.currentPrice,
      currency: input.currency,
      maturityDate: input.maturityDate,
      interestRatePct: input.interestRatePct,
      note: input.note,
      priceUpdatedAt: DateTime(2026, 12, 17),
      valueMinor: 1,
    );
    assets = [...assets, made];
    return made;
  }

  @override
  Future<Asset> update(String id, int version, AssetPatch patch) async {
    calls.add('update');
    patched = patch;
    patchedVersion = version;
    if (writeError case final e?) throw e;
    final old = assets.firstWhere((a) => a.id == id);
    final saved = Asset(
      id: id,
      version: version + 1,
      klass: old.klass,
      name: patch.name ?? old.name,
      symbol: old.symbol,
      quantity: patch.quantity ?? old.quantity,
      avgBuyPrice: old.avgBuyPrice,
      currentPrice: patch.currentPrice ?? old.currentPrice,
      currency: old.currency,
      priceUpdatedAt: old.priceUpdatedAt,
      valueMinor: old.valueMinor,
    );
    assets = [for (final a in assets) a.id == id ? saved : a];
    return saved;
  }

  /// What the last [swap] sent.
  ({String from, String to, String out, String arrives})? swapped;

  @override
  Future<AssetSwapped> swap(
    Asset from,
    Asset to, {
    required String out,
    required String arrives,
  }) async {
    calls.add('swap');
    swapped = (from: from.id, to: to.id, out: out, arrives: arrives);
    if (writeError case final e?) throw e;
    return (from: from, to: to);
  }

  /// What each [sell] sent, with its key.
  final sold =
      <
        ({String id, String quantity, String account, int amount, String key})
      >[];

  @override
  Future<Asset?> sell(
    Asset asset, {
    required String quantity,
    required String accountId,
    required int amountMinor,
    required String idempotencyKey,
  }) async {
    calls.add('sell');
    sold.add((
      id: asset.id,
      quantity: quantity,
      account: accountId,
      amount: amountMinor,
      key: idempotencyKey,
    ));
    if (writeError case final e?) throw e;
    return asset;
  }

  @override
  Future<void> archive(String id) async {
    calls.add('archive:$id');
    if (writeError case final e?) throw e;
    assets = [
      for (final a in assets)
        if (a.id != id) a,
    ];
  }
}

WealthSummary emptySummary(String currency) => WealthSummary(
  currency: currency,
  accountsMinor: 0,
  investmentsMinor: 0,
  debtsMinor: 0,
  netMinor: 0,
);
