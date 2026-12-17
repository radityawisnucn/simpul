import 'package:intl/intl.dart';

/// Largest amount the app accepts (FR-ONB-13).
const maxAmountMinor = 999999999999;

/// Display format for [minor] units (BR-44). Integers only, never doubles.
String formatMoney(int minor, String currency, String locale) {
  final id = locale.startsWith('id');
  final grouped = NumberFormat.decimalPattern(id ? 'id' : 'en');
  final sign = minor < 0 ? '-' : '';
  final value = minor.abs();
  if (currency != 'USD') {
    return '$sign${id ? 'Rp ' : 'Rp'}${grouped.format(value)}';
  }
  final cents = (value % 100).toString().padLeft(2, '0');
  return '$sign${id ? r'US$' : r'$'}${grouped.format(value ~/ 100)}'
      '${id ? ',' : '.'}$cents';
}

/// Minor units for what the user typed; null when it is not a valid amount.
/// USD takes a comma or a point as the decimal mark when 1 or 2 digits follow.
int? parseMoney(String text, String currency) {
  var whole = text.trim();
  var cents = '';
  if (currency == 'USD') {
    final decimals = RegExp(r'[.,](\d{1,2})$').firstMatch(whole);
    if (decimals != null) {
      cents = decimals[1]!;
      whole = whole.substring(0, decimals.start);
    }
    cents = cents.padRight(2, '0');
  }
  final digits = '${whole.replaceAll(RegExp(r'[.,\s]'), '')}$cents';
  if (digits.isEmpty) return 0;
  if (!RegExp(r'^\d+$').hasMatch(digits)) return null;
  final value = int.tryParse(digits);
  return value == null || value > maxAmountMinor ? null : value;
}

/// [minor] as the plain number [parseMoney] reads back, no symbol or grouping.
String plainMoney(int minor, String currency) {
  if (currency != 'USD') return '$minor';
  final cents = (minor % 100).toString().padLeft(2, '0');
  return '${minor ~/ 100}.$cents';
}
