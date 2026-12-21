import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/features/fx/domain/fx_math.dart';

void main() {
  group('convertMinor (BR-28)', () {
    test('dollars to rupiah multiply by the rate', () {
      expect(
        convertMinor(10000, from: 'USD', to: 'IDR', rate: '16250'),
        1625000,
      );
    });

    test('rupiah to dollars divide by the rate', () {
      expect(
        convertMinor(1625000, from: 'IDR', to: 'USD', rate: '16250'),
        10000,
      );
    });

    test('a tie goes to the even neighbour', () {
      int usd(int cents) =>
          convertMinor(cents, from: 'USD', to: 'IDR', rate: '50');
      expect([usd(1), usd(3), usd(5)], [0, 2, 2]);
    });

    test('the same currency, or one that is not IDR or USD, is unchanged', () {
      expect(convertMinor(7, from: 'IDR', to: 'IDR', rate: '16250'), 7);
      expect(convertMinor(7, from: 'EUR', to: 'IDR', rate: '16250'), 7);
    });

    test('the largest amount is exact on ten decimals', () {
      // 999999999999 × 16789.1234 / 100, rounded half to even.
      expect(
        convertMinor(999999999999, from: 'USD', to: 'IDR', rate: '16789.1234'),
        167891233999832,
      );
    });
  });

  group('impliedRate', () {
    test('rupiah over dollars, per dollar', () {
      expect(
        impliedRate(
          outMinor: 1625000,
          outCurrency: 'IDR',
          inMinor: 10000,
          inCurrency: 'USD',
        ),
        '16250',
      );
    });

    test('ten decimals, half to even', () {
      expect(
        impliedRate(
          outMinor: 600,
          outCurrency: 'USD',
          inMinor: 100000,
          inCurrency: 'IDR',
        ),
        '16666.6666666667',
      );
    });

    test('same currency or a zero side has no rate', () {
      expect(
        impliedRate(
          outMinor: 5,
          outCurrency: 'IDR',
          inMinor: 5,
          inCurrency: 'IDR',
        ),
        isNull,
      );
      expect(
        impliedRate(
          outMinor: 0,
          outCurrency: 'IDR',
          inMinor: 5,
          inCurrency: 'USD',
        ),
        isNull,
      );
    });
  });

  group('deviates (BR-33)', () {
    test('exactly 5% is not a deviation', () {
      expect(deviates('17062.5', '16250'), isFalse);
      expect(deviates('15437.5', '16250'), isFalse);
    });

    test('a hair past 5% is', () {
      expect(deviates('17062.5001', '16250'), isTrue);
      expect(deviates('15437.4999', '16250'), isTrue);
    });
  });
}
