import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/features/budgets/domain/target_progress.dart';

void main() {
  test('the percent rounds down, in integers', () {
    expect(targetProgressPercent(0, 6000000), 0);
    expect(targetProgressPercent(1, 3), 33);
    expect(targetProgressPercent(600000, 6000000), 10);
    expect(targetProgressPercent(5999999, 6000000), 99);
  });

  test('it stops at 100 and never goes below 0', () {
    expect(targetProgressPercent(6000000, 6000000), 100);
    expect(targetProgressPercent(9000000, 6000000), 100);
    expect(targetProgressPercent(-5, 100), 0);
  });

  test('a target that is not positive is 0', () {
    expect(targetProgressPercent(100, 0), 0);
    expect(targetProgressPercent(100, -1), 0);
  });

  test('a target at the largest amount does not overflow', () {
    expect(targetProgressPercent(999999999999, 999999999999), 100);
    expect(targetProgressPercent(499999999999, 999999999999), 49);
  });

  test('reached needs a positive target and at least that saved', () {
    expect(targetReached(6000000, 6000000), isTrue);
    expect(targetReached(6500000, 6000000), isTrue);
    expect(targetReached(5999999, 6000000), isFalse);
    expect(targetReached(100, 0), isFalse);
  });
}
