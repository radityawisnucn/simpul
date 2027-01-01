import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/features/wealth/domain/asset.dart';
import 'package:simpul/features/wealth/domain/asset_catalog.dart';

void main() {
  test('what an asset is follows from its name', () {
    for (final (text, klass, symbol, currency) in [
      ('btc', AssetClass.crypto, 'BTC', null),
      ('Solana', AssetClass.crypto, 'SOL', null),
      ('beli bitcoin di Indodax', AssetClass.crypto, 'BTC', null),
      ('aapl', AssetClass.stock, 'AAPL', 'USD'),
      ('Apple', AssetClass.stock, 'AAPL', 'USD'),
      ('V', AssetClass.stock, 'V', 'USD'),
      ('bbca', AssetClass.stock, 'BBCA', 'IDR'),
      ('BCA', AssetClass.stock, 'BBCA', 'IDR'),
      ('saham telkom', AssetClass.stock, 'TLKM', 'IDR'),
      ('Emas Antam 5 gram', AssetClass.gold, null, null),
      ('Deposito BCA', AssetClass.deposit, null, null),
      ('Reksa dana Bibit', AssetClass.fund, null, null),
      ('KPR rumah', AssetClass.debt, null, null),
      ('Garuda', AssetClass.stock, 'GIAA', 'IDR'),
      ('saham cimb niaga', AssetClass.stock, 'BNGA', 'IDR'),
      ('micron', AssetClass.stock, 'MU', 'USD'),
      ('GOOD', AssetClass.stock, 'GOOD', 'IDR'),
      ('LINK', AssetClass.crypto, 'LINK', null),
    ]) {
      final a = detectAsset(text);
      expect(
        (a?.klass, a?.symbol, a?.currency),
        (klass, symbol, currency),
        reason: text,
      );
    }
    for (final text in [
      '',
      'v',
      'se',
      'link',
      'cost',
      'good',
      'bumi',
      'Mobil Toyota',
      'Tabungan Mandiri',
      'Rumah',
    ]) {
      expect(detectAsset(text), isNull, reason: text);
    }
  });

  test('no symbol is in the lists twice', () {
    final seen = <String>{};
    for (final a in knownAssets) {
      expect(seen.add('${a.klass.name} ${a.symbol}'), isTrue, reason: a.symbol);
    }
  });

  test('suggestions: the symbol first, then names', () {
    expect(assetsLike('sol').first.symbol, 'SOL');
    expect(assetsLike('bank').map((a) => a.symbol), contains('BBCA'));
    expect(assetsLike('bank'), hasLength(4));
    expect(assetsLike('x'), isEmpty);
    expect(assetsLike('zzz'), isEmpty);
  });

  // A coin the app offers to follow but the server does not is a 400.
  test('the coins are those the server follows', () {
    final go = File('../api/internal/market/client.go').readAsStringSync();
    final map = go.substring(
      go.indexOf('var coins'),
      go.indexOf('// Known reports'),
    );
    final server = {
      for (final m in RegExp('"([A-Z]+)": "').allMatches(map)) m[1]!,
    };
    expect(followedCoins, server);
    expect(followedSymbol(AssetClass.crypto, ' btc '), 'BTC');
    expect(followedSymbol(AssetClass.crypto, 'NOPE'), isNull);
    expect(followedSymbol(AssetClass.stock, 'BTC'), isNull);
    expect(followedSymbol(AssetClass.gold, ''), 'XAU');
  });
}
