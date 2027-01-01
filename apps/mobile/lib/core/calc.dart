const operators = '+−×÷';

/// [expression] (plain decimals and `+ − × ÷`, `×÷` first) in units of
/// 10^-[decimals], rounded half away from zero. A trailing operator is
/// ignored. Null when it divides by zero.
BigInt? calculate(String expression, {int decimals = 0}) {
  final tokens = [
    for (final m in RegExp(r'\d+(?:\.\d*)?|[+−×÷]').allMatches(expression))
      m[0]!,
  ];
  if (tokens.isNotEmpty && operators.contains(tokens.last)) {
    tokens.removeLast();
  }
  if (tokens.isEmpty) return BigInt.zero;

  // Exact fractions: nothing is rounded before the end.
  (BigInt, BigInt) read(String t) {
    final [whole, ...rest] = t.split('.');
    final digits = rest.isEmpty ? '' : rest.first;
    return (BigInt.parse('$whole$digits'), BigInt.from(10).pow(digits.length));
  }

  var sum = (BigInt.zero, BigInt.one);
  var term = read(tokens.first);
  var sign = BigInt.one;
  void add() =>
      sum = (sum.$1 * term.$2 + sign * term.$1 * sum.$2, sum.$2 * term.$2);
  for (var i = 1; i + 1 < tokens.length; i += 2) {
    final (n, d) = read(tokens[i + 1]);
    switch (tokens[i]) {
      case '×':
        term = (term.$1 * n, term.$2 * d);
      case '÷':
        if (n == BigInt.zero) return null;
        term = (term.$1 * d, term.$2 * n);
      case final op:
        add();
        sign = op == '+' ? BigInt.one : -BigInt.one;
        term = (n, d);
    }
  }
  add();
  final (n, d) = sum;
  final scaled = n.abs() * BigInt.from(10).pow(decimals) * BigInt.two + d;
  return n.sign < 0
      ? -(scaled ~/ (d * BigInt.two))
      : scaled ~/ (d * BigInt.two);
}

/// [units] of 10^-[decimals] as a plain decimal without trailing zeros.
String plainUnits(BigInt units, int decimals) {
  final one = BigInt.from(10).pow(decimals);
  final rest = (units % one)
      .toString()
      .padLeft(decimals, '0')
      .replaceFirst(RegExp(r'0+$'), '');
  return rest.isEmpty ? '${units ~/ one}' : '${units ~/ one}.$rest';
}
