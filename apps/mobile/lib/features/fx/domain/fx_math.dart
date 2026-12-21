/// Rate math for the one stored pair, USD to IDR (BR-28, BR-33). Rates are
/// decimal strings with at most ten decimals; everything runs on `BigInt`
/// (the web build has 53-bit ints), never on a float.
library;

/// Decimal places of a stored rate.
const _rateDecimals = 10;

final _ten = BigInt.from(10);

int _exponent(String currency) => currency == 'USD' ? 2 : 0;

bool _isPair(String a, String b) =>
    (a == 'USD' && b == 'IDR') || (a == 'IDR' && b == 'USD');

/// (unscaled digits, digits after the point) of a plain decimal.
(BigInt, int) _scaled(String decimal) {
  final parts = decimal.split('.');
  final fraction = parts.length > 1 ? parts[1] : '';
  return (BigInt.parse(parts[0] + fraction), fraction.length);
}

/// `n / d` rounded half to even, for positive [d].
BigInt _divHalfEven(BigInt n, BigInt d) {
  final q = n ~/ d;
  final twice = (n - q * d) * BigInt.two;
  final cmp = twice.compareTo(d);
  return cmp > 0 || (cmp == 0 && q.isOdd) ? q + BigInt.one : q;
}

/// [rate] as an integer count of 1e-10.
BigInt _rateUnits(String rate) {
  final (u, s) = _scaled(rate);
  return s <= _rateDecimals
      ? u * _ten.pow(_rateDecimals - s)
      : _divHalfEven(u, _ten.pow(s - _rateDecimals));
}

/// [minor] of [from] in [to] at [rate] (IDR per USD): `round_half_even(minor
/// × 10^(e_to − e_from) × r)`, with 1/r for IDR to USD. Anything but the two
/// currencies stays as it is.
int convertMinor(
  int minor, {
  required String from,
  required String to,
  required String rate,
}) {
  if (!_isPair(from, to)) return minor;
  final r = _rateUnits(rate);
  final scale = _ten.pow(_rateDecimals);
  final amount = BigInt.from(minor);
  // minor × 10^(e_to − e_from) × r is a fraction of 100 and 1e10 parts.
  final n = from == 'USD' ? amount * r : amount * BigInt.from(100) * scale;
  final d = from == 'USD' ? BigInt.from(100) * scale : r;
  return _divHalfEven(n, d).toInt();
}

/// The IDR per USD behind one transfer: IDR minor × 100 / USD minor, half to
/// even at ten decimals, trailing zeros dropped. Null when the sides are not
/// one IDR and one USD, or one is not above zero.
String? impliedRate({
  required int outMinor,
  required String outCurrency,
  required int inMinor,
  required String inCurrency,
}) {
  if (!_isPair(outCurrency, inCurrency) || outMinor <= 0 || inMinor <= 0) {
    return null;
  }
  final (usd, idr) = outCurrency == 'USD'
      ? (outMinor, inMinor)
      : (inMinor, outMinor);
  final units = _divHalfEven(
    BigInt.from(idr) * BigInt.from(100) * _ten.pow(_rateDecimals),
    BigInt.from(usd),
  );
  final digits = units.toString().padLeft(_rateDecimals + 1, '0');
  final whole = digits.substring(0, digits.length - _rateDecimals);
  final fraction = digits
      .substring(digits.length - _rateDecimals)
      .replaceFirst(RegExp(r'0+$'), '');
  return fraction.isEmpty ? whole : '$whole.$fraction';
}

/// BR-33: `|implied − reference| / reference > 5%`, compared exactly.
bool deviates(String implied, String reference) {
  final ref = _rateUnits(reference);
  return (_rateUnits(implied) - ref).abs() * BigInt.from(20) > ref;
}
