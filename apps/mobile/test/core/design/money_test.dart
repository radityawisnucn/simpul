import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/core/design/money.dart';

void main() {
  String id(int minor, [String currency = 'IDR']) =>
      formatMoney(minor, currency: currency, locale: 'id');

  test('IDR has no decimals, dot thousands, no space after Rp', () {
    expect(id(1240000), 'Rp1.240.000');
  });

  test('zero', () => expect(id(0), 'Rp0'));

  test('negative uses the minus sign U+2212', () {
    expect(id(-45000), '−Rp45.000');
  });

  test('13-digit amount keeps every digit', () {
    expect(id(1234567890123), 'Rp1.234.567.890.123');
  });

  test('USD has two decimals from minor units, Indonesian separators', () {
    expect(id(1250, 'USD'), 'US\$12,50');
  });

  test('English locale uses comma thousands', () {
    expect(formatMoney(1240000, currency: 'IDR', locale: 'en'), 'Rp1,240,000');
  });

  test('unknown currency throws instead of guessing a symbol', () {
    expect(() => id(100, 'EUR'), throwsArgumentError);
  });

  test('breakableMoney allows wraps only after thousands separators', () {
    expect(breakableMoney('Rp1.240.000'), 'Rp1.\u200B240.\u200B000');
    expect(breakableMoney('US\$12,50'), 'US\$12,50');
    expect(breakableMoney('US\$1.234,50'), 'US\$1.\u200B234,50');
  });
}
