import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/features/setup/domain/money.dart';

void main() {
  test('plainMoney reads back as the same minor units (BR-44)', () {
    for (final (minor, currency) in [
      (320000, 'IDR'),
      (1000, 'USD'),
      (1050, 'USD'),
      (5, 'USD'),
      (0, 'USD'),
    ]) {
      expect(parseMoney(plainMoney(minor, currency), currency), minor);
    }
    expect(plainMoney(1000, 'USD'), '10.00');
  });
}
