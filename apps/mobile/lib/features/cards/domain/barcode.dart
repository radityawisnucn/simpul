import 'package:qr/qr.dart';

import 'member_card.dart';

/// Code128 symbols 0..106 as alternating bar and space widths in modules,
/// bar first. 103..105 are the start codes A, B and C; 106 is the stop.
const code128Widths = [
  '212222', '222122', '222221', '121223', '121322', '131222', '122213',
  '122312', '132212', '221213', '221312', '231212', '112232', '122132',
  '122231', '113222', '123122', '123221', '223211', '221132', '221231',
  '213212', '223112', '312131', '311222', '321122', '321221', '312212',
  '322112', '322211', '212123', '212321', '232121', '111323', '131123',
  '131321', '112313', '132113', '132311', '211313', '231113', '231311',
  '112133', '112331', '132131', '113123', '113321', '133121', '313121',
  '211331', '231131', '213113', '213311', '213131', '311123', '311321',
  '331121', '312113', '312311', '332111', '314111', '221411', '431111',
  '111224', '111422', '121124', '121421', '141122', '141221', '112214',
  '112412', '122114', '122411', '142112', '142211', '241211', '221114',
  '413111', '241112', '134111', '111242', '121142', '121241', '114212',
  '124112', '124211', '411212', '421112', '421211', '212141', '214121',
  '412121', '111143', '111341', '131141', '114113', '114311', '411113',
  '411311', '113141', '114131', '311141', '411131', '211412', '211214',
  '211232', '2331112', //
];

const _startB = 104;
const _stop = 106;

/// Code39 as nine elements, bar first: n is narrow, w is wide.
const code39Patterns = {
  '0': 'nnnwwnwnn', '1': 'wnnwnnnnw', '2': 'nnwwnnnnw', '3': 'wnwwnnnnn',
  '4': 'nnnwwnnnw', '5': 'wnnwwnnnn', '6': 'nnwwwnnnn', '7': 'nnnwnnwnw',
  '8': 'wnnwnnwnn', '9': 'nnwwnnwnn', //
  'A': 'wnnnnwnnw', 'B': 'nnwnnwnnw', 'C': 'wnwnnwnnn', 'D': 'nnnnwwnnw',
  'E': 'wnnnwwnnn', 'F': 'nnwnwwnnn', 'G': 'nnnnnwwnw', 'H': 'wnnnnwwnn',
  'I': 'nnwnnwwnn', 'J': 'nnnnwwwnn', 'K': 'wnnnnnnww', 'L': 'nnwnnnnww',
  'M': 'wnwnnnnwn', 'N': 'nnnnwnnww', 'O': 'wnnnwnnwn', 'P': 'nnwnwnnwn',
  'Q': 'nnnnnnwww', 'R': 'wnnnnnwwn', 'S': 'nnwnnnwwn', 'T': 'nnnnwnwwn',
  'U': 'wwnnnnnnw', 'V': 'nwwnnnnnw', 'W': 'wwwnnnnnn', 'X': 'nwnnwnnnw',
  'Y': 'wwnnwnnnn', 'Z': 'nwwnwnnnn', //
  '-': 'nwnnnnwnw', '.': 'wwnnnnwnn', ' ': 'nwwnnnwnn', '*': 'nwnnwnwnn',
  r'$': 'nwnwnwnnn', '/': 'nwnwnnnwn', '+': 'nwnnnwnwn', '%': 'nnnwnwnwn',
};

// EAN13 left digits in L code; R is its complement and G the reversed R.
const _eanL = [
  '0001101', '0011001', '0010011', '0111101', '0100011', //
  '0110001', '0101111', '0111011', '0110111', '0001011',
];
const _eanParity = [
  'LLLLLL', 'LLGLGG', 'LLGGLG', 'LLGGGL', 'LGLLGG', //
  'LGGLLG', 'LGGGLL', 'LGLGLG', 'LGLGGL', 'LGGLGL',
];

/// Bars (true) and spaces (false) of [value], left to right, one entry per
/// module. The value must already pass `validateCardNumber`; anything else
/// throws an [ArgumentError]. A quiet zone is the caller's to draw.
List<bool> barModules(String value, CodeFormat format) {
  final number = value.trim();
  final error = validateCardNumber(number, format);
  if (error != null) {
    throw ArgumentError.value(value, 'value', 'not a valid $format: $error');
  }
  return switch (format) {
    CodeFormat.qr => throw ArgumentError('QR is a matrix: use qrMatrix'),
    CodeFormat.code128 => _code128(number),
    CodeFormat.ean13 => _ean13(number),
    CodeFormat.code39 => _code39(number),
  };
}

/// The QR matrix of [value] at error correction level M, row by row, true for
/// a dark module (ADR-0024). Validated like [barModules]; the quiet zone is
/// the caller's to draw.
List<List<bool>> qrMatrix(String value) {
  final number = value.trim();
  final error = validateCardNumber(number, CodeFormat.qr);
  if (error != null) {
    throw ArgumentError.value(value, 'value', 'not a valid QR number: $error');
  }
  final image = QrImage(QrCode(payload: QrPayload.fromString(number)));
  return [
    for (var r = 0; r < image.moduleCount; r++)
      [for (var c = 0; c < image.moduleCount; c++) image.isDark(r, c)],
  ];
}

List<bool> _runs(Iterable<(bool, int)> runs) => [
  for (final (bar, width) in runs) ...List.filled(width, bar),
];

List<bool> _widths(String widths) => _runs([
  for (final (i, w) in widths.split('').indexed) (i.isEven, int.parse(w)),
]);

List<bool> _code128(String value) {
  final symbols = [for (final c in value.codeUnits) c - 32];
  var sum = _startB;
  for (final (i, s) in symbols.indexed) {
    sum += (i + 1) * s;
  }
  return [
    for (final s in [_startB, ...symbols, sum % 103, _stop])
      ..._widths(code128Widths[s]),
  ];
}

List<bool> _bits(String pattern) => [
  for (final c in pattern.split('')) c == '1',
];

List<bool> _ean13(String value) {
  final digits = [for (final c in value.codeUnits) c - 0x30];
  String l(int d) => _eanL[d];
  String r(int d) => _eanL[d].split('').map((b) => b == '0' ? '1' : '0').join();
  String g(int d) => r(d).split('').reversed.join();
  final parity = _eanParity[digits[0]];
  final out = StringBuffer('101');
  for (var i = 0; i < 6; i++) {
    out.write(parity[i] == 'L' ? l(digits[i + 1]) : g(digits[i + 1]));
  }
  out.write('01010');
  for (var i = 7; i < 13; i++) {
    out.write(r(digits[i]));
  }
  out.write('101');
  return _bits(out.toString());
}

List<bool> _code39(String value) {
  const wide = 3;
  final out = <bool>[];
  for (final (i, c) in '*$value*'.split('').indexed) {
    // One narrow space separates characters.
    if (i > 0) out.add(false);
    out.addAll(
      _runs([
        for (final (j, e) in code39Patterns[c]!.split('').indexed)
          (j.isEven, e == 'w' ? wide : 1),
      ]),
    );
  }
  return out;
}
