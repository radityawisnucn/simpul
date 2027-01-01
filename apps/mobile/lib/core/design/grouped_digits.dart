import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

String _style(String locale) => locale.startsWith('id') ? 'id' : 'en';

/// The decimal mark of [locale].
String decimalMark(String locale) => _style(locale) == 'id' ? ',' : '.';

/// A plain decimal ("1234.5") as it is typed in [locale] ("1.234,5").
String groupPlain(String plain, String locale) {
  final parts = plain.split('.');
  final whole = NumberFormat.decimalPattern(
    _style(locale),
  ).format(int.parse(parts.first));
  return parts.length < 2 ? whole : '$whole${decimalMark(locale)}${parts.last}';
}

/// What [groupPlain] and [GroupedDigits] write, back as a plain decimal.
String ungroup(String text, String locale) => text
    .replaceAll(decimalMark(locale) == ',' ? '.' : ',', '')
    .replaceAll(' ', '')
    .replaceAll(',', '.');

/// Digits grouped as typed (`3.250.000`), with up to [decimals] of them after
/// a decimal mark.
class GroupedDigits extends TextInputFormatter {
  GroupedDigits(
    this.locale, {
    this.decimals = 0,
    this.maxWhole = 999999999999,
    this.readPasted,
  });

  final String locale;
  final int decimals;

  /// Refused above this, so a stored amount is never out of range.
  final int maxWhole;

  /// Reads a pasted amount, whose marks can be of either style, as a plain
  /// decimal; null keeps the digits only.
  final String? Function(String text)? readPasted;

  static final _nonDigit = RegExp(r'\D');
  static final _cents = RegExp(r'[.,]\d{1,2}$');

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final mark = decimalMark(locale);
    final pasted = newValue.text.length - oldValue.text.length > 1;
    var typed = newValue.text;
    if (pasted && decimals == 0) {
      typed = typed.replaceFirst(_cents, '');
    } else if (pasted) {
      final plain = readPasted?.call(typed);
      if (plain != null && plain.isNotEmpty) {
        typed = plain.replaceAll('.', mark);
      }
    } else if (decimals > 0 && !oldValue.text.contains(mark)) {
      // Either mark starts the decimals: the other one never groups by hand.
      final at = newValue.selection.end - 1;
      if (typed.length > oldValue.text.length &&
          at >= 0 &&
          (typed[at] == '.' || typed[at] == ',')) {
        typed = typed.replaceRange(at, at + 1, mark);
      }
    }

    final cut = decimals == 0 ? -1 : typed.indexOf(mark);
    final whole = (cut < 0 ? typed : typed.substring(0, cut)).replaceAll(
      _nonDigit,
      '',
    );
    var rest = cut < 0
        ? ''
        : typed.substring(cut + 1).replaceAll(_nonDigit, '');
    if (rest.length > decimals) rest = rest.substring(0, decimals);
    if (whole.isEmpty && cut < 0) return TextEditingValue.empty;
    final number = whole.length > 15
        ? null
        : int.parse(whole.isEmpty ? '0' : whole);
    if (number == null || number > maxWhole) return oldValue;
    final text = groupPlain(cut < 0 ? '$number' : '$number.$rest', locale);

    // The cursor stays after the same number of digits and marks.
    bool counts(String c) => !_nonDigit.hasMatch(c) || (cut >= 0 && c == mark);
    var left =
        newValue.selection.end < 0 || typed.length != newValue.text.length
        ? text.length
        : typed
              .substring(0, newValue.selection.end)
              .split('')
              .where(counts)
              .length;
    var offset = 0;
    while (offset < text.length && left > 0) {
      if (counts(text[offset])) left--;
      offset++;
    }
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: offset),
    );
  }
}
