import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/features/cards/domain/member_card.dart';

void main() {
  group('validateCardNumber (BR-40)', () {
    test('an empty or blank number is required', () {
      for (final f in CodeFormat.values) {
        expect(validateCardNumber('', f), CardError.required);
        expect(validateCardNumber('   ', f), CardError.required);
      }
    });

    test('the number is trimmed before it is checked', () {
      expect(validateCardNumber('  4006381333931 ', CodeFormat.ean13), isNull);
    });

    test('up to 64 characters', () {
      expect(validateCardNumber('1' * 64, CodeFormat.code128), isNull);
      expect(
        validateCardNumber('1' * 65, CodeFormat.code128),
        CardError.tooLong,
      );
    });

    test('Code128 takes printable ASCII only', () {
      expect(validateCardNumber('Abc 12~!', CodeFormat.code128), isNull);
      expect(validateCardNumber('café', CodeFormat.code128), CardError.charset);
      expect(validateCardNumber('a\tb', CodeFormat.code128), CardError.charset);
    });

    test('Code39 takes 0-9 A-Z - . space \$ / + % and no lower case', () {
      expect(validateCardNumber('AB-12.3 \$/+%', CodeFormat.code39), isNull);
      expect(validateCardNumber('ab', CodeFormat.code39), CardError.charset);
      expect(validateCardNumber('A*B', CodeFormat.code39), CardError.charset);
    });

    test('EAN13 needs 12 digits or 13 with a valid check digit', () {
      // BR-40: 13 digits, check digit included; 12 would be refused by the server.
      expect(
        validateCardNumber('400638133393', CodeFormat.ean13),
        CardError.ean13Length,
      );
      expect(validateCardNumber('4006381333931', CodeFormat.ean13), isNull);
      expect(validateCardNumber('8801227648219', CodeFormat.ean13), isNull);
      expect(
        validateCardNumber('4006381333932', CodeFormat.ean13),
        CardError.checkDigit,
      );
      expect(
        validateCardNumber('40063813339', CodeFormat.ean13),
        CardError.ean13Length,
      );
      expect(
        validateCardNumber('40063813339311', CodeFormat.ean13),
        CardError.ean13Length,
      );
      expect(
        validateCardNumber('40063813339A', CodeFormat.ean13),
        CardError.ean13Length,
      );
    });
  });

  group('validateCardName', () {
    test('required once trimmed, up to 40 characters', () {
      expect(validateCardName(''), CardError.required);
      expect(validateCardName('  '), CardError.required);
      expect(validateCardName('Alfamart'), isNull);
      expect(validateCardName('x' * 41), CardError.tooLong);
    });
  });

  group('MemberCard', () {
    const card = MemberCard(
      id: 'c1',
      name: 'Alfamart',
      number: '880122764821',
      format: CodeFormat.code128,
    );

    test('shows the last four characters', () {
      expect(card.lastFour, '4821');
      expect(card.copyWith(number: '12').lastFour, '12');
    });

    test('groups digits by four under the code, leaves other numbers', () {
      expect(card.displayNumber, '8801 2276 4821');
      expect(card.copyWith(number: 'GYM-0264').displayNumber, 'GYM-0264');
    });
  });
}
