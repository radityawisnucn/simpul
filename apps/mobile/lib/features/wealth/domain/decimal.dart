/// Decimal strings for quantity and price, as the API sends them. Everything
/// runs on `BigInt`, so no value passes through a binary float.
library;

final _plain = RegExp(r'^(\d*)(?:[.,](\d+))?$');

/// [text] as a normalised decimal string ("2,50" is "2.5"), or null when it is
/// empty, negative, not a number, or longer than the API accepts.
String? parseDecimal(
  String text, {
  int maxFraction = 8,
  int maxInteger = 16,
}) {
  final m = _plain.firstMatch(text.trim());
  if (m == null) return null;
  final whole = m[1]!.replaceFirst(RegExp(r'^0+(?=\d)'), '');
  final fraction = (m[2] ?? '').replaceFirst(RegExp(r'0+$'), '');
  if (m[1]!.isEmpty && m[2] == null) return null;
  if (whole.length > maxInteger || fraction.length > maxFraction) return null;
  return _join(whole.isEmpty ? '0' : whole, fraction);
}

String _join(String whole, String fraction) =>
    fraction.isEmpty ? whole : '$whole.$fraction';

/// [value] with its point moved [places] to the right (negative: left).
/// A lot is 100 shares: `shiftDecimal('2', 2)` is `'200'`.
String shiftDecimal(String value, int places) {
  final parts = value.split('.');
  final digits = parts[0] + (parts.length > 1 ? parts[1] : '');
  var point = parts[0].length + places;
  var all = digits;
  if (point < 0) {
    all = '0' * -point + all;
    point = 0;
  } else if (point > all.length) {
    all = all + '0' * (point - all.length);
  }
  final whole = all.substring(0, point).replaceFirst(RegExp(r'^0+(?=\d)'), '');
  final fraction = all.substring(point).replaceFirst(RegExp(r'0+$'), '');
  return _join(whole.isEmpty ? '0' : whole, fraction);
}

/// (unscaled digits, digits after the point) of a normalised decimal.
(BigInt, int) _scaled(String value) {
  final parts = value.split('.');
  final fraction = parts.length > 1 ? parts[1] : '';
  return (BigInt.parse(parts[0] + fraction), fraction.length);
}

BigInt _divHalfEven(BigInt n, BigInt d) {
  final q = n ~/ d;
  final twice = (n - q * d) * BigInt.two;
  final cmp = twice.compareTo(d);
  if (cmp > 0 || (cmp == 0 && q.isOdd)) return q + BigInt.one;
  return q;
}

/// `round_half_even(quantity x price x 10^exponent)` in minor units (BR-30).
int valueMinor(String quantity, String price, int exponent) {
  final (q, qs) = _scaled(quantity);
  final (p, ps) = _scaled(price);
  final scaled = q * p * BigInt.from(10).pow(exponent);
  return _divHalfEven(scaled, BigInt.from(10).pow(qs + ps)).toInt();
}

/// [pnlMinor] over [costMinor] in tenths of a percent, half to even; null
/// without a cost.
int? pctTenths(int pnlMinor, int costMinor) {
  if (costMinor == 0) return null;
  final n = BigInt.from(pnlMinor.abs()) * BigInt.from(1000);
  final tenths = _divHalfEven(n, BigInt.from(costMinor.abs())).toInt();
  return (pnlMinor < 0) == (costMinor < 0) ? tenths : -tenths;
}

/// The API's percent string ("12.8", "-4.3") in tenths of a percent.
int tenths(String pct) {
  final negative = pct.startsWith('-');
  final parts = (negative ? pct.substring(1) : pct).split('.');
  final first = parts.length > 1 && parts[1].isNotEmpty ? parts[1][0] : '0';
  final value = int.parse('${parts[0]}$first');
  return negative ? -value : value;
}

String _group(String digits, String mark) {
  final out = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) out.write(mark);
    out.write(digits[i]);
  }
  return out.toString();
}

/// "2,5" or "2.5" with the locale's marks and no trailing zeros.
String formatDecimal(String value, String locale) {
  final id = locale.startsWith('id');
  final parts = value.split('.');
  final fraction = parts.length > 1
      ? parts[1].replaceFirst(RegExp(r'0+$'), '')
      : '';
  final whole = _group(parts[0], id ? '.' : ',');
  return fraction.isEmpty ? whole : '$whole${id ? ',' : '.'}$fraction';
}

/// The IDR-per-USD rate with at most two decimals, half up.
String formatRate(String rate, String locale) {
  final (u, s) = _scaled(rate);
  final ten = BigInt.from(10);
  final cents = s <= 2
      ? u * ten.pow(2 - s)
      : (u + BigInt.from(5) * ten.pow(s - 3)) ~/ ten.pow(s - 2);
  final digits = cents.toString().padLeft(3, '0');
  final whole = digits.substring(0, digits.length - 2);
  final fraction = digits.substring(digits.length - 2);
  return formatDecimal('$whole.$fraction', locale);
}
