/// How the number is drawn. QR is in FR-CRD-01 but needs an encoder (ADR).
enum CodeFormat { code128, ean13, code39 }

/// The pattern behind the colour on a card face.
enum CardDesign { rings, waves, squares, plain }

/// Error keys of the card form; the UI maps each to a localized message.
abstract final class CardError {
  static const required = 'required';
  static const tooLong = 'tooLong';
  static const charset = 'charset';
  static const ean13Length = 'ean13Length';
  static const checkDigit = 'checkDigit';
}

const maxCardNumberLength = 64;
const maxCardNameLength = 40;

/// BR-41: 50 cards per user.
const maxCards = 50;

/// How many colours the form offers; the face maps an index to a gradient.
const cardColorCount = 8;

class MemberCard {
  const MemberCard({
    required this.id,
    required this.name,
    this.note,
    required this.number,
    required this.format,
    this.colorIndex = 0,
    this.design = CardDesign.rings,
    this.favorite = false,
  });

  final String id;
  final String name;
  final String? note;
  final String number;
  final CodeFormat format;
  final int colorIndex;
  final CardDesign design;
  final bool favorite;

  /// What the list shows instead of the number.
  String get lastFour =>
      number.length <= 4 ? number : number.substring(number.length - 4);

  /// Digits are grouped by four, as printed on a card; anything else is kept.
  String get displayNumber => RegExp(r'^\d+$').hasMatch(number)
      ? [
          for (var i = 0; i < number.length; i += 4)
            number.substring(i, i + 4 > number.length ? number.length : i + 4),
        ].join(' ')
      : number;

  MemberCard copyWith({String? number, bool? favorite}) => MemberCard(
    id: id,
    name: name,
    note: note,
    number: number ?? this.number,
    format: format,
    colorIndex: colorIndex,
    design: design,
    favorite: favorite ?? this.favorite,
  );
}

String? validateCardName(String name) {
  final trimmed = name.trim();
  if (trimmed.isEmpty) return CardError.required;
  if (trimmed.length > maxCardNameLength) return CardError.tooLong;
  return null;
}

/// EAN13 check digit of the first twelve digits.
int ean13CheckDigit(String twelve) {
  var sum = 0;
  for (var i = 0; i < 12; i++) {
    sum += (twelve.codeUnitAt(i) - 0x30) * (i.isEven ? 1 : 3);
  }
  return (10 - sum % 10) % 10;
}

/// BR-40: the number is trimmed first; returns an error key or null.
String? validateCardNumber(String number, CodeFormat format) {
  final value = number.trim();
  if (value.isEmpty) return CardError.required;
  if (value.length > maxCardNumberLength) return CardError.tooLong;
  switch (format) {
    case CodeFormat.code128:
      if (!RegExp(r'^[\x20-\x7E]+$').hasMatch(value)) return CardError.charset;
    case CodeFormat.code39:
      if (!RegExp(r'^[0-9A-Z\-. $/+%]+$').hasMatch(value)) {
        return CardError.charset;
      }
    case CodeFormat.ean13:
      if (!RegExp(r'^\d{12}(\d)?$').hasMatch(value)) {
        return CardError.ean13Length;
      }
      if (value.length == 13 &&
          ean13CheckDigit(value) != value.codeUnitAt(12) - 0x30) {
        return CardError.checkDigit;
      }
  }
  return null;
}
