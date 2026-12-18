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
