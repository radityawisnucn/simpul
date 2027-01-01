import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/core/calc.dart';
import 'package:simpul/features/money_view/calc.dart';

void main() {
  test('multiplies and divides before adding, without doubles', () {
    expect(evaluate('25000'), 25000);
    expect(evaluate('1000+2000×3'), 7000);
    expect(evaluate('100000÷3'), 33333);
    expect(evaluate('5÷2'), 3); // half rounds up
    expect(evaluate('10000−2500−500'), 7000);
    expect(evaluate('7÷2×2'), 7); // rounded at the end only
    expect(calculate('0.1+0.2', decimals: 2), BigInt.from(30));
    expect(calculate('1−2.5', decimals: 1), BigInt.from(-15));
  });

  test('an unfinished expression counts what is complete', () {
    expect(evaluate(''), 0);
    expect(evaluate('25000+'), 25000);
  });

  test('null when there is no usable amount', () {
    expect(evaluate('5÷0'), isNull);
    expect(evaluate('999999999999×2'), isNull);
    expect(evaluate('99999999999999999999'), isNull);
  });
}
