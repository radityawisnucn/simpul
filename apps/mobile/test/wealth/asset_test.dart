import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/features/wealth/domain/asset.dart';

import '../support/wealth_fixtures.dart';

void main() {
  test('a stock shows lots, the rest shows its quantity as it is', () {
    expect(assetFixture('a', quantity: '200').shownQuantity, '2');
    expect(assetFixture('a', quantity: '250').shownQuantity, '2.5');
    expect(assetFixture('a', quantity: '50').shownQuantity, '0.5');
    expect(
      assetFixture('a', klass: AssetClass.gold, quantity: '5').shownQuantity,
      '5',
    );
  });

  test('formatPercent shows one decimal with the locale mark', () {
    expect(formatPercent(32, 'id'), '+3,2%');
    expect(formatPercent(32, 'en'), '+3.2%');
    expect(formatPercent(-43, 'id'), '-4,3%');
    expect(formatPercent(-5, 'en'), '-0.5%');
    expect(formatPercent(0, 'id'), '0,0%');
    expect(formatPercent(1000, 'en'), '+100.0%');
    expect(formatPercent(40, 'id', signed: false), '4,0%');
  });

  test('groupAssets orders classes and sorts each by the value shown', () {
    final small = assetFixture('small', klass: AssetClass.gold, value: 1);
    final big = assetFixture('big', klass: AssetClass.gold, value: 2);
    final stock = assetFixture('stock');
    final debt = assetFixture('debt', klass: AssetClass.debt);

    final groups = groupAssets([debt, small, big, stock], (a) => a.valueMinor);

    expect(groups.map((g) => g.$1), [
      AssetClass.stock,
      AssetClass.gold,
      AssetClass.debt,
    ]);
    expect(groups[1].$2.map((a) => a.id), ['big', 'small']);
  });

  test('FxRate converts with integer rounding both ways', () {
    final rate = FxRate(idrPerUsd: 16250, asOf: DateTime(2026, 12, 7));
    expect(rate.convert(16250, from: 'IDR', to: 'USD'), 100);
    expect(rate.convert(24840000, from: 'IDR', to: 'USD'), 152862);
    expect(rate.convert(-16250, from: 'IDR', to: 'USD'), -100);
    expect(rate.convert(100, from: 'USD', to: 'IDR'), 16250);
    expect(rate.convert(5, from: 'IDR', to: 'IDR'), 5);
  });

  test('exponentOf gives USD cents and the rest none', () {
    expect(exponentOf('USD'), 2);
    expect(exponentOf('IDR'), 0);
  });

  test('the wealth domain uses no double', () {
    for (final file in ['asset.dart', 'decimal.dart']) {
      final source = File(
        'lib/features/wealth/domain/$file',
      ).readAsStringSync();
      expect(
        RegExp(r'\bdouble\b|\bnum\b|\.toDouble').hasMatch(source),
        isFalse,
        reason: file,
      );
    }
  });
}
