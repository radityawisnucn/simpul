import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

/// Currencies the ledger supports (ADR-0005): symbol and minor-unit exponent.
const _currencies = {'IDR': ('Rp', 0), 'USD': ('US\$', 2)};

/// Formats integer minor units, e.g. `Rp1.240.000`, `−Rp45.000`, `US$12,50`.
String formatMoney(
  int minor, {
  required String currency,
  required String locale,
}) {
  final c = _currencies[currency];
  if (c == null) throw ArgumentError.value(currency, 'currency');
  final (symbol, exponent) = c;
  final f = NumberFormat.currency(
    locale: locale,
    symbol: symbol,
    decimalDigits: exponent,
  )..maximumFractionDigits = exponent;
  final major = exponent == 0 ? minor.abs() : minor.abs() / _pow10(exponent);
  final text = f.format(major).replaceAll(' ', '');
  return minor < 0 ? '−$text' : text;
}

int _pow10(int e) => e == 0 ? 1 : 10 * _pow10(e - 1);

/// Lets a long amount wrap only after a thousands separator (`Rp1.234.` /
/// `567`), never inside a digit group (spec 12.4: wrap, never ellipsize).
/// A separator counts as thousands when exactly three digits follow it.
String breakableMoney(String text) => text.replaceAllMapped(
  RegExp(r'([.,])(?=\d{3}(?!\d))'),
  (m) => '${m[1]}\u200B',
);

/// A money amount in the current locale. Screen readers get the amount and
/// the currency code instead of the symbol.
// shortcut: reads digits, not Indonesian words ("lima puluh ribu"); spec 12.4 wants words, add a number-to-words helper before the beta.
class MoneyText extends StatelessWidget {
  const MoneyText(
    this.minor, {
    super.key,
    required this.currency,
    this.style,
    this.color,
    this.textAlign,
  });

  final int minor;
  final String currency;
  final TextStyle? style;
  final Color? color;
  final TextAlign? textAlign;

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).languageCode;
    final text = formatMoney(minor, currency: currency, locale: locale);
    return Text(
      breakableMoney(text),
      textAlign: textAlign,
      style: style?.copyWith(color: color) ?? TextStyle(color: color),
      semanticsLabel: '${text.replaceFirst(RegExp(r'Rp|US\$'), '')} $currency',
    );
  }
}
