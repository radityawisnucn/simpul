import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/features/money_view/money_view.dart';
import 'package:simpul/features/wealth/domain/asset.dart';

Asset _asset({
  AssetClass klass = AssetClass.stock,
  int quantityMilli = 200000,
  int avg = 9400,
  int now = 9700,
}) => Asset(
  id: 'a',
  name: 'BBCA',
  klass: klass,
  quantityMilli: quantityMilli,
  avgPriceMinor: avg,
  currentPriceMinor: now,
  priceDate: DateTime(2026, 12, 7),
);

void main() {
  test('2 lot of 100 shares at Rp9.700 is worth Rp1.940.000', () {
    final a = _asset();
    expect(a.valueMinor, 1940000);
    expect(a.costMinor, 1880000);
    expect(a.gainMinor, 60000);
  });

  test('gain percent is whole tenths computed from integers', () {
    expect(_asset().gainPermille, 32);
    expect(_asset(now: 9400).gainPermille, 0);
    expect(_asset(now: 9000).gainMinor, -80000);
    expect(_asset(now: 9000).gainPermille, -43);
    expect(_asset(avg: 0).gainPermille, 0);
  });

  test('a fractional quantity keeps integer rounding', () {
    // 2,5 gram at Rp1.450.000 per gram.
    final gold = _asset(
      klass: AssetClass.gold,
      quantityMilli: 2500,
      avg: 1400000,
      now: 1450000,
    );
    expect(gold.valueMinor, 3625000);
    expect(gold.gainMinor, 125000);
    // 0,001 of a coin at Rp1.500 rounds half up.
    expect(_asset(quantityMilli: 1, now: 1500).valueMinor, 2);
    expect(_asset(quantityMilli: 1, now: 1499).valueMinor, 1);
  });

  test('formatPercent shows one decimal with the locale mark', () {
    expect(formatPercent(32, 'id'), '+3,2%');
    expect(formatPercent(32, 'en'), '+3.2%');
    expect(formatPercent(-43, 'id'), '-4,3%');
    expect(formatPercent(-5, 'en'), '-0.5%');
    expect(formatPercent(0, 'id'), '0,0%');
    expect(formatPercent(1000, 'en'), '+100.0%');
  });

  test('formatMilli drops trailing zeros', () {
    expect(formatMilli(2000, 'id'), '2');
    expect(formatMilli(2500, 'id'), '2,5');
    expect(formatMilli(250, 'en'), '0.25');
    expect(formatMilli(1, 'en'), '0.001');
    expect(formatPercent(40, 'id', signed: false), '4,0%');
  });

  test('parseMilli reads whole and decimal quantities', () {
    expect(parseMilli('2'), 2000);
    expect(parseMilli(' 2,5 '), 2500);
    expect(parseMilli('0.25'), 250);
    expect(parseMilli('1.5'), 1500);
    expect(parseMilli('0,001'), 1);
    expect(parseMilli(''), 0);
    expect(parseMilli('abc'), isNull);
    expect(parseMilli('1,2,3'), isNull);
    expect(parseMilli('99999999999999'), isNull);
  });

  test('valueFits refuses a value above the app limit', () {
    expect(valueFits(200000, 9700), isTrue);
    expect(valueFits(1000, 999999999999), isTrue);
    expect(valueFits(1001, 999999999999), isFalse);
    expect(valueFits(0, 5), isTrue);
  });

  test('groupAssets orders classes and sorts each by value', () {
    final small = _asset(klass: AssetClass.gold, quantityMilli: 1000);
    final big = Asset(
      id: 'b',
      name: 'Emas',
      klass: AssetClass.gold,
      quantityMilli: 5000,
      avgPriceMinor: 1,
      currentPriceMinor: 1450000,
      priceDate: DateTime(2026, 12, 1),
    );
    final stock = _asset();
    final groups = groupAssets([small, big, stock]);
    expect(groups.map((g) => g.$1), [AssetClass.stock, AssetClass.gold]);
    expect(groups[1].$2.map((a) => a.id), ['b', 'a']);
  });

  test('net worth is wallets plus investments minus debts', () {
    const view = MoneyView(
      currency: 'IDR',
      freeFundsMinor: 0,
      budgets: [],
      wallets: [
        WalletView(
          id: 'w',
          institutionCode: 'bca',
          institutionName: 'BCA',
          name: 'Gaji',
          currency: 'IDR',
          budgeted: true,
          balanceMinor: 8600000,
          freeFundsMinor: 0,
        ),
      ],
    );
    final s = wealthOf(view, [_asset()]);
    expect(s.walletsMinor, 8600000);
    expect(s.investmentsMinor, 1940000);
    expect(s.debtsMinor, 0);
    expect(s.netMinor, 10540000);
    expect(s.gainMinor, 60000);
    expect(wealthOf(view, []).netMinor, 8600000);
  });

  test('FxRate converts with integer rounding both ways', () {
    final rate = FxRate(idrPerUsd: 16250, asOf: DateTime(2026, 12, 7));
    expect(rate.convert(16250, from: 'IDR', to: 'USD'), 100);
    expect(rate.convert(24840000, from: 'IDR', to: 'USD'), 152862);
    expect(rate.convert(-16250, from: 'IDR', to: 'USD'), -100);
    expect(rate.convert(100, from: 'USD', to: 'IDR'), 16250);
    expect(rate.convert(5, from: 'IDR', to: 'IDR'), 5);
  });

  test('the wealth domain uses no double', () {
    final source = File(
      'lib/features/wealth/domain/asset.dart',
    ).readAsStringSync();
    expect(RegExp(r'\bdouble\b|\bnum\b|\.toDouble').hasMatch(source), isFalse);
  });
}
