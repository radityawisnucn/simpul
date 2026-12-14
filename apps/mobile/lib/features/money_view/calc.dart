import '../setup/domain/money.dart';

/// The keypad's `+ − × ÷` on minor units (FR-TXN-12); `×÷` first, division
/// rounds half up. A trailing operator is ignored. Null when the result is not
/// an amount: division by zero or above [maxAmountMinor].
int? evaluate(String expression) {
  final tokens = [
    for (final m in RegExp(r'\d+|[+−×÷]').allMatches(expression)) m[0]!,
  ];
  if (tokens.isNotEmpty && '+−×÷'.contains(tokens.last)) {
    tokens.removeLast();
  }
  if (tokens.isEmpty) return 0;

  // BigInt: a product can pass 64 bits before the limit is checked.
  var sum = BigInt.zero;
  var term = BigInt.parse(tokens.first);
  var sign = BigInt.one;
  for (var i = 1; i + 1 < tokens.length; i += 2) {
    final next = BigInt.parse(tokens[i + 1]);
    switch (tokens[i]) {
      case '×':
        term *= next;
      case '÷':
        if (next == BigInt.zero) return null;
        term = (term * BigInt.two + next) ~/ (next * BigInt.two);
      case final op:
        sum += sign * term;
        sign = op == '+' ? BigInt.one : -BigInt.one;
        term = next;
    }
  }
  sum += sign * term;
  return sum.abs() > BigInt.from(maxAmountMinor) ? null : sum.toInt();
}
