import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/features/setup/domain/money.dart';

void main() {
  test('formats IDR and USD the way BR-44 says', () {
    expect(formatMoney(1250000, 'IDR', 'id'), 'Rp 1.250.000');
    expect(formatMoney(1250000, 'IDR', 'en'), 'Rp1,250,000');
    expect(formatMoney(125005, 'USD', 'id'), 'US\$1.250,05');
    expect(formatMoney(125005, 'USD', 'en'), '\$1,250.05');
    expect(formatMoney(-8500000, 'IDR', 'id'), '-Rp 8.500.000');
    expect(formatMoney(-5, 'USD', 'en'), '-\$0.05');
  });

  test('parses typed amounts into minor units without floats', () {
    expect(parseMoney('3.250.000', 'IDR'), 3250000);
    expect(parseMoney('', 'IDR'), 0);
    expect(parseMoney('40', 'USD'), 4000);
    expect(parseMoney('40,5', 'USD'), 4050);
    expect(parseMoney('1.250,05', 'USD'), 125005);
    expect(parseMoney('1,250.05', 'USD'), 125005);
    expect(parseMoney('0.29', 'USD'), 29);
    expect(parseMoney('999999999999', 'IDR'), maxAmountMinor);
    expect(parseMoney('1000000000000', 'IDR'), isNull);
    expect(parseMoney('99999999999999999999', 'IDR'), isNull);
    expect(parseMoney('abc', 'IDR'), isNull);
  });
}
