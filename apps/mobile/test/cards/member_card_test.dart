import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simpul_api/simpul_api.dart' as api;
import 'package:simpul/features/cards/domain/member_card.dart';
import 'package:simpul/features/cards/presentation/card_face.dart';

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
    test('required once trimmed, up to 60 characters', () {
      expect(validateCardName(''), CardError.required);
      expect(validateCardName('  '), CardError.required);
      expect(validateCardName('Alfamart'), isNull);
      expect(validateCardName('x' * 60), isNull);
      expect(validateCardName('x' * 61), CardError.tooLong);
    });
  });

  group('validateCardNote', () {
    test('optional, up to 140 characters once trimmed', () {
      expect(validateCardNote(''), isNull);
      expect(validateCardNote('  '), isNull);
      expect(validateCardNote('x' * 140), isNull);
      expect(validateCardNote('x' * 141), CardError.tooLong);
    });
  });

  group('QR', () {
    test('takes printable ASCII like Code128', () {
      expect(validateCardNumber('https://x.id/a?b=1', CodeFormat.qr), isNull);
      expect(validateCardNumber('café', CodeFormat.qr), CardError.charset);
      expect(validateCardNumber('x' * 64, CodeFormat.qr), isNull);
      expect(validateCardNumber('x' * 65, CodeFormat.qr), CardError.tooLong);
      expect(validateCardNumber('  ', CodeFormat.qr), CardError.required);
    });
  });

  group('colours', () {
    test(
      'every palette colour keeps 4.5:1 with the ink chosen for its face',
      () {
        for (final hex in cardPalette) {
          final (top, _) = cardGradientOf(colorOfHex(hex));
          expect(
            contrastRatio(cardInk(top), top),
            greaterThanOrEqualTo(4.5),
            reason: hex,
          );
        }
      },
    );

    test('any colour the server holds gets a readable ink', () {
      for (final hex in ['#14160F', '#FFFFFF', '#FFD400', '#00FF00']) {
        final (top, _) = cardGradientOf(colorOfHex(hex));
        expect(
          contrastRatio(cardInk(top), top),
          greaterThanOrEqualTo(4.5),
          reason: hex,
        );
      }
    });

    test(
      'colorOfHex reads #RRGGBB and falls back to the first palette colour',
      () {
        expect(colorOfHex('#14160F'), const Color(0xFF14160F));
        expect(colorOfHex('#14160f'), const Color(0xFF14160F));
        expect(colorOfHex('red'), colorOfHex(cardPalette.first));
        expect(colorOfHex(''), colorOfHex(cardPalette.first));
      },
    );

    test('hexOf is the inverse of colorOfHex', () {
      for (final hex in cardPalette) {
        expect(hexOf(colorOfHex(hex)), hex);
      }
    });
  });

  group('memberCardOf', () {
    api.MemberCard wire({
      api.MemberCardFormat format = api.MemberCardFormat.CODE128,
      String? note,
    }) => api.MemberCard(
      (b) => b
        ..id = 'id-1'
        ..name = 'Alfamart'
        ..cardNumber = '880122764821'
        ..cardNumberLast4 = '4821'
        ..codeFormat = format
        ..color = '#3B3EC4'
        ..category = api.MemberCardCategory.FOOD
        ..note = note
        ..isFavorite = true
        ..sortOrder = 3
        ..createdAt = DateTime.utc(2026, 12, 1)
        ..updatedAt = DateTime.utc(2026, 12, 1),
    );

    test('maps every field', () {
      final card = memberCardOf(wire(note: 'Member'));
      expect(card.id, 'id-1');
      expect(card.name, 'Alfamart');
      expect(card.number, '880122764821');
      expect(card.format, CodeFormat.code128);
      expect(card.color, const Color(0xFF3B3EC4));
      expect(card.note, 'Member');
      expect(card.favorite, isTrue);
      expect(card.sortOrder, 3);
      expect(card.category, CardCategory.food);
    });

    test('maps all four formats and a missing note', () {
      expect(
        memberCardOf(wire(format: api.MemberCardFormat.QR)).format,
        CodeFormat.qr,
      );
      expect(
        memberCardOf(wire(format: api.MemberCardFormat.EAN13)).format,
        CodeFormat.ean13,
      );
      expect(
        memberCardOf(wire(format: api.MemberCardFormat.CODE39)).format,
        CodeFormat.code39,
      );
      expect(memberCardOf(wire()).note, isNull);
    });
  });

  group('MemberCard', () {
    const card = MemberCard(
      id: 'c1',
      name: 'Alfamart',
      number: '880122764821',
      format: CodeFormat.code128,
      color: Color(0xFF3B3EC4),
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
