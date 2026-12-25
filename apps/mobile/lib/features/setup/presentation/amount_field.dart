import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/design/ask_text_dialog.dart';
import '../../../core/design/grouped_digits.dart';
import '../../../core/design/simpul_field.dart';
import '../../../l10n/gen/app_localizations.dart';
import '../domain/money.dart';

/// [minor] as it is typed, without the symbol.
String amountText(int minor, String currency, String locale) =>
    formatMoney(minor, currency, locale).replaceFirst(RegExp(r'^\D+'), '');

/// The symbol of the app's money format (BR-44): "Rp " or "US$".
String moneySymbol(String currency, String locale) =>
    formatMoney(0, currency, locale).replaceFirst(RegExp(r'\d.*'), '');

/// [text] was typed in [from]: what it is in [to]. Whole units only out of
/// USD: keeping the cents would multiply the amount by 100.
String retyped(String text, String from, String to, String locale) {
  final minor = parseMoney(text, from);
  if (from == to || minor == null || text.trim().isEmpty) return text;
  final whole = from == 'USD' ? minor ~/ 100 : minor;
  return groupPlain('$whole', locale);
}

/// Groups the thousands of an amount while it is typed.
TextInputFormatter moneyDigits(String currency, String locale) =>
    currency == 'USD'
    ? GroupedDigits(
        locale,
        decimals: 2,
        maxWhole: maxAmountMinor ~/ 100,
        readPasted: (text) {
          final minor = parseMoney(text, currency);
          return minor == null ? null : plainMoney(minor, currency);
        },
      )
    : GroupedDigits(locale);

/// Money input on its own line: the symbol, then grouped digits.
class AmountField extends StatelessWidget {
  const AmountField({
    super.key,
    required this.controller,
    required this.currency,
    required this.onChanged,
    this.error,
    this.style,
  });

  final TextEditingController controller;
  final String currency;
  final ValueChanged<String> onChanged;
  final String? error;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final locale = AppLocalizations.of(context).localeName;
    return TextField(
      controller: controller,
      keyboardType: TextInputType.numberWithOptions(decimal: currency == 'USD'),
      inputFormatters: [moneyDigits(currency, locale)],
      style: style,
      onChanged: onChanged,
      decoration: InputDecoration(
        hintText: '0',
        // Keeps the prefix visible while the field is empty.
        floatingLabelBehavior: FloatingLabelBehavior.always,
        prefixText: moneySymbol(currency, locale),
        errorText: error,
        errorMaxLines: 3,
      ),
    );
  }
}

/// A `SimpulField` that takes money: it names the currency and groups the
/// thousands.
class MoneyField extends StatelessWidget {
  const MoneyField({
    super.key,
    required this.label,
    required this.controller,
    required this.currency,
    this.error,
    this.onChanged,
  });

  final String label;
  final TextEditingController controller;
  final String currency;
  final String? error;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    final locale = AppLocalizations.of(context).localeName;
    return SimpulField(
      label: label,
      controller: controller,
      error: error,
      hint: '0',
      prefix: moneySymbol(currency, locale).trim(),
      keyboardType: TextInputType.numberWithOptions(decimal: currency == 'USD'),
      formatters: [moneyDigits(currency, locale)],
      onChanged: onChanged,
    );
  }
}

/// Asks for one amount in minor units; null when cancelled. The dialog stays
/// open until [valid] accepts it.
Future<int?> askMoney(
  BuildContext context, {
  required String title,
  required String inputId,
  required String saveId,
  required String currency,
  int? initialMinor,
  bool Function(int minor)? valid,
}) async {
  final locale = AppLocalizations.of(context).localeName;
  final text = await askText(
    context,
    title: title,
    inputId: inputId,
    saveId: saveId,
    initial: initialMinor == null
        ? ''
        : amountText(initialMinor, currency, locale),
    numeric: true,
    prefix: moneySymbol(currency, locale),
    formatters: [moneyDigits(currency, locale)],
    valid: (t) {
      final minor = parseMoney(t, currency);
      return minor != null && (valid?.call(minor) ?? true);
    },
  );
  return text == null ? null : parseMoney(text, currency);
}
