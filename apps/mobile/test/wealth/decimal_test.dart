import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/features/wealth/domain/decimal.dart';

void main() {
  test('parseDecimal reads a point or a comma and normalises', () {
    expect(parseDecimal('2'), '2');
    expect(parseDecimal(' 2,5 '), '2.5');
    expect(parseDecimal('0.25'), '0.25');
    expect(parseDecimal('007.500'), '7.5');
    expect(parseDecimal('.5'), '0.5');
    expect(parseDecimal('12.0'), '12');
  });

  test('parseDecimal refuses what the API would refuse', () {
    expect(parseDecimal(''), isNull);
    expect(parseDecimal('abc'), isNull);
    expect(parseDecimal('1,2,3'), isNull);
    expect(parseDecimal('-1'), isNull);
    expect(parseDecimal('1.123456789'), isNull);
    expect(parseDecimal('12345678901234567'), isNull);
    expect(parseDecimal('1.12345', maxFraction: 4), isNull);
    expect(parseDecimal('1.1234', maxFraction: 4), '1.1234');
  });

  test('shiftDecimal moves the point for lots and shares', () {
    expect(shiftDecimal('2', 2), '200');
    expect(shiftDecimal('2.5', 2), '250');
    expect(shiftDecimal('250', -2), '2.5');
    expect(shiftDecimal('200', -2), '2');
    expect(shiftDecimal('50', -2), '0.5');
    expect(shiftDecimal('0.25', 2), '25');
  });

  test('valueMinor rounds half to even like the server (BR-30)', () {
    expect(valueMinor('200', '9700', 0), 1940000);
    expect(valueMinor('5', '1450000', 0), 7250000);
    expect(valueMinor('1', '7050000', 0), 7050000);
    // 1537.5 and 1538.5 minor units both land on an even number.
    expect(valueMinor('1.5', '10.25', 2), 1538);
    expect(valueMinor('1.5', '10.26', 2), 1539);
    expect(valueMinor('0.5', '3', 0), 2);
    expect(valueMinor('0.5', '5', 0), 2);
    expect(valueMinor('0', '5', 0), 0);
  });

  test('valueFits refuses a value past the ledger ceiling', () {
    expect(valueFits('200', '9700', 0), isTrue);
    expect(valueFits('1', '999999999999', 0), isTrue);
    expect(valueFits('1', '1000000000000', 0), isFalse);
    expect(valueFits('2', '999999999999', 0), isFalse);
    // 10^24 x 10^20 would wrap a 64-bit integer; it must still be refused.
    expect(
      valueFits('9999999999999999.99999999', '9999999999999999.9999', 2),
      isFalse,
    );
  });

  test('parsePrice reads grouping and decimal marks per currency', () {
    expect(parsePrice('9700', 'IDR'), '9700');
    expect(parsePrice('9.700', 'IDR'), '9700');
    expect(parsePrice('1.250.000', 'IDR'), '1250000');
    expect(parsePrice('0.125', 'IDR'), '0.125');
    expect(parsePrice('1,5', 'IDR'), '1.5');
    expect(parsePrice('190.25', 'USD'), '190.25');
    expect(parsePrice('190,25', 'USD'), '190.25');
    expect(parsePrice('1.234,5', 'USD'), '1234.5');
    expect(parsePrice('1,234.5', 'USD'), '1234.5');
    expect(parsePrice('0.1234', 'USD'), '0.1234');
    expect(parsePrice('1.23456', 'USD'), isNull);
    expect(parsePrice('', 'IDR'), isNull);
    expect(parsePrice('abc', 'IDR'), isNull);
  });

  test('parsePrice accepts zero, which the schema allows (price >= 0)', () {
    expect(parsePrice('0', 'IDR'), '0');
    expect(parsePrice('0,00', 'USD'), '0');
    expect(parsePrice('0.0', 'IDR'), '0');
  });

  test('parsePrice reads a lone comma on USD as grouping before 3 digits', () {
    expect(parsePrice('65,000', 'USD'), '65000');
    expect(parsePrice('1,500', 'USD'), '1500');
    expect(parsePrice('0,500', 'USD'), '0.5');
    expect(parsePrice('190,25', 'USD'), '190.25');
    expect(parsePrice('190.250', 'USD'), '190.25');
    expect(parsePrice('1,234,567', 'USD'), '1234567');
  });

  test('editablePrice reads back as the same price on both currencies', () {
    for (final c in ['IDR', 'USD']) {
      for (final p in [
        '12.3450',
        '1.1250',
        '9700.0000',
        '0.1250',
        '190.2500',
      ]) {
        final shown = editablePrice(p);
        expect(
          parsePrice(shown, c),
          parseDecimal(p),
          reason: '$c $p -> $shown',
        );
      }
    }
    expect(editablePrice('12.3450'), '12.3450');
    expect(editablePrice('9700.0000'), '9700');
    expect(editablePrice(null), '');
  });

  test('tenths reads a percent with one decimal', () {
    expect(tenths('12.8'), 128);
    expect(tenths('-4.3'), -43);
    expect(tenths('0.0'), 0);
    expect(tenths('100'), 1000);
  });

  test('pctTenths is PnL over cost, half to even, null without a cost', () {
    expect(pctTenths(60000, 1880000), 32);
    expect(pctTenths(-80000, 1880000), -43);
    expect(pctTenths(5, 0), isNull);
  });

  test('formatDecimal uses the locale mark and drops trailing zeros', () {
    expect(formatDecimal('2', 'id'), '2');
    expect(formatDecimal('2.5', 'id'), '2,5');
    expect(formatDecimal('2.5', 'en'), '2.5');
    expect(formatDecimal('0.001', 'en'), '0.001');
    expect(formatDecimal('1000000', 'id'), '1.000.000');
  });

  test('formatRate shows at most two decimals', () {
    expect(formatRate('16250', 'id'), '16.250');
    expect(formatRate('16789.1234', 'id'), '16.789,12');
    expect(formatRate('16789.1234', 'en'), '16,789.12');
    expect(formatRate('16789.9999', 'en'), '16,790');
  });
}
