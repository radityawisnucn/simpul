import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/core/design/grouped_digits.dart';
import 'package:simpul/features/setup/domain/money.dart';
import 'package:simpul/features/setup/presentation/amount_field.dart';

/// [keys] typed one by one at the end.
String _typed(TextInputFormatter f, String keys) {
  var v = TextEditingValue.empty;
  for (final k in keys.split('')) {
    final text = v.text + k;
    v = f.formatEditUpdate(
      v,
      TextEditingValue(
        text: text,
        selection: TextSelection.collapsed(offset: text.length),
      ),
    );
  }
  return v.text;
}

String _pasted(TextInputFormatter f, String text) => f
    .formatEditUpdate(TextEditingValue.empty, TextEditingValue(text: text))
    .text;

void main() {
  test('rupiah are grouped as they are typed', () {
    expect(_typed(moneyDigits('IDR', 'id'), '3250000'), '3.250.000');
    expect(_typed(moneyDigits('IDR', 'en'), '3250000'), '3,250,000');
  });

  test('dollars keep two decimals, whichever mark is typed', () {
    final id = moneyDigits('USD', 'id');
    for (final keys in ['1234,56', '1234.56', '1234,567']) {
      expect(_typed(id, keys), '1.234,56', reason: keys);
    }
    expect(_typed(moneyDigits('USD', 'en'), '1234.5'), '1,234.5');
    expect(_typed(id, ',5'), '0,5');
    // Four digits typed, not one and a fraction.
    expect(parseMoney(_typed(id, '1234'), 'USD'), 123400);
    expect(parseMoney(_typed(id, '1234,56'), 'USD'), 123456);
  });

  test('a pasted amount of either style is read once', () {
    final id = moneyDigits('USD', 'id');
    expect(_pasted(id, r'1,234.56'), '1.234,56');
    expect(_pasted(id, '1.234,56'), '1.234,56');
  });

  test('changing the currency never multiplies the amount', () {
    expect(retyped('1.234,56', 'USD', 'IDR', 'id'), '1.234');
    expect(retyped('1.234', 'IDR', 'USD', 'id'), '1.234');
    expect(parseMoney('1.234', 'USD'), 123400);
    expect(retyped('', 'IDR', 'USD', 'id'), '');
  });

  test('a price goes to text and back', () {
    for (final p in ['190.25', '12.345', '65000', '0.0125']) {
      expect(ungroup(groupPlain(p, 'id'), 'id'), p);
      expect(ungroup(groupPlain(p, 'en'), 'en'), p);
    }
  });
}
