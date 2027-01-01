import '../../core/calc.dart';
import '../setup/domain/money.dart';

/// The keypad's `+ − × ÷` on minor units (FR-TXN-12). Null when the result is
/// not an amount: division by zero or above [maxAmountMinor].
int? evaluate(String expression) {
  final result = calculate(expression);
  return result == null || result.abs() > BigInt.from(maxAmountMinor)
      ? null
      : result.toInt();
}
