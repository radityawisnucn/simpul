/// Decimal strings for quantity and price, as the API sends them. Everything
/// runs on `BigInt`, so no value passes through a binary float.
library;

final _plain = RegExp(r'^(\d*)(?:[.,](\d+))?$');

/// [text] as a normalised decimal string ("2,50" is "2.5"), or null when it is
/// empty, negative, not a number, or longer than the API accepts.
String? parseDecimal(String text, {int maxFraction = 8, int maxInteger = 16}) {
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

BigInt _valueBig(String quantity, String price, int exponent) {
  final (q, qs) = _scaled(quantity);
  final (p, ps) = _scaled(price);
  final scaled = q * p * BigInt.from(10).pow(exponent);
  return _divHalfEven(scaled, BigInt.from(10).pow(qs + ps));
}

/// Below, at or above zero as [a] is less than, equal to or more than [b].
int compareDecimal(String a, String b) =>
    _minus(a, b).$1.compareTo(BigInt.zero);

/// `a + b`.
String addDecimal(String a, String b) {
  final (x, xs) = _scaled(a);
  final (y, ys) = _scaled(b);
  final scale = xs > ys ? xs : ys;
  final ten = BigInt.from(10);
  final n = x * ten.pow(scale - xs) + y * ten.pow(scale - ys);
  return shiftDecimal('$n', -scale);
}

/// `a - b`, which must not be below zero.
String subtractDecimal(String a, String b) {
  final (n, scale) = _minus(a, b);
  assert(n >= BigInt.zero, '$a - $b is negative');
  return shiftDecimal('$n', -scale);
}

(BigInt, int) _minus(String a, String b) {
  final (x, xs) = _scaled(a);
  final (y, ys) = _scaled(b);
  final scale = xs > ys ? xs : ys;
  final ten = BigInt.from(10);
  return (x * ten.pow(scale - xs) - y * ten.pow(scale - ys), scale);
}

/// How many units at [toPrice] the value of [quantity] at [fromPrice] buys,
/// rounded down to [digits] decimals. [rate] is IDR per USD and only read when
/// the currencies differ. Null when the target has no price.
String? swapQuantity(
  String quantity,
  String fromPrice,
  String toPrice, {
  required String fromCurrency,
  required String toCurrency,
  String? rate,
  int digits = 8,
}) {
  final (q, qs) = _scaled(quantity);
  final (p, ps) = _scaled(fromPrice);
  final (t, ts) = _scaled(toPrice);
  if (t == BigInt.zero) return null;
  final ten = BigInt.from(10);
  var n = q * p * ten.pow(ts + digits);
  var d = t * ten.pow(qs + ps);
  if (fromCurrency != toCurrency) {
    if (rate == null) return null;
    final (r, rs) = _scaled(rate);
    if (r == BigInt.zero) return null;
    if (fromCurrency == 'USD') {
      n *= r;
      d *= ten.pow(rs);
    } else {
      n *= ten.pow(rs);
      d *= r;
    }
  }
  return shiftDecimal('${n ~/ d}', -digits);
}

/// The ledger ceiling for one amount (999,999,999,999 minor units).
final _ceiling = BigInt.parse('999999999999');

/// `round_half_even(quantity x price x 10^exponent)` in minor units (BR-30).
/// Check [valueFits] first: a value past the ceiling is not an `int`.
int valueMinor(String quantity, String price, int exponent) =>
    _valueBig(quantity, price, exponent).toInt();

/// False when the value would pass the ledger ceiling, which the API answers
/// with 400 `INVALID`.
bool valueFits(String quantity, String price, int exponent) =>
    _valueBig(quantity, price, exponent) <= _ceiling;

/// A price of zero or more from what the user typed, up to four decimals, or
/// null. With both marks the last is the decimal one; a repeated mark is
/// grouping; a single mark is grouping only with three digits after it and
/// something other than 0 before it, and on USD only for a comma ("65,000" is
/// sixty-five thousand, "190.250" is 190.25).
String? parsePrice(String text, String currency) {
  var t = text.trim().replaceAll(RegExp(r'\s'), '');
  final point = t.contains('.'), comma = t.contains(',');
  if (point && comma) {
    final decimal = t.lastIndexOf('.') > t.lastIndexOf(',') ? '.' : ',';
    final group = decimal == '.' ? ',' : '.';
    t = t.replaceAll(group, '').replaceAll(decimal, '.');
  } else if (point || comma) {
    final mark = point ? '.' : ',';
    final parts = t.split(mark);
    final grouping =
        parts.length > 2 ||
        (parts.last.length == 3 &&
            parts.first != '0' &&
            (currency != 'USD' || mark == ','));
    t = grouping ? parts.join() : parts.join('.');
  }
  return parseDecimal(t, maxFraction: 4);
}

/// [price] from the API as text for the edit field. A fraction of exactly
/// three digits gets a fourth, so [parsePrice] does not read it as grouping.
String editablePrice(String? price) {
  if (price == null) return '';
  final n = parseDecimal(price) ?? price;
  final fraction = n.contains('.') ? n.split('.')[1] : '';
  return fraction.length == 3 ? '${n}0' : n;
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

/// [tenths] of a percent as the API writes it: 32 is "3.2", -5 is "-0.5".
String tenthsText(int tenths) =>
    '${tenths < 0 ? '-' : ''}${tenths.abs() ~/ 10}.${tenths.abs() % 10}';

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
