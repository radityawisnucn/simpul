import 'package:flutter/painting.dart';
import 'package:simpul_api/simpul_api.dart' as api;

/// How the number is drawn. QR goes through `qrMatrix` (ADR-0024); the other
/// three are linear codes drawn by `barModules`.
enum CodeFormat { qr, code128, ean13, code39 }

/// The pattern behind the colour on a card face. The API has no field for it,
/// so a card takes one from its id.
enum CardDesign { rings, waves, squares, plain }

/// What a card is for, in the order the groups are shown (ADR-0045).
enum CardCategory { shopping, food, sport, fun, travel, other }

/// Error keys of the card form; the UI maps each to a localized message.
abstract final class CardError {
  static const required = 'required';
  static const tooLong = 'tooLong';
  static const charset = 'charset';
  static const ean13Length = 'ean13Length';
  static const checkDigit = 'checkDigit';
}

const maxCardNumberLength = 64;
const maxCardNameLength = 60;
const maxCardNoteLength = 140;

/// BR-41: 50 cards per user.
const maxCards = 50;

/// The colours the form offers, as stored (`#RRGGBB`), the same in light and
/// dark. A card from elsewhere may hold any other colour.
const cardPalette = [
  '#3B3EC4',
  '#4A20D8',
  '#7A3E9D',
  '#5838C2',
  '#6550AC',
  '#475569',
  '#0369A1',
  '#0A0B12',
];

/// `#RRGGBB`, case-insensitive; anything else is the first palette colour.
Color colorOfHex(String hex) {
  final value = RegExp(r'^#([0-9a-fA-F]{6})$').firstMatch(hex)?.group(1);
  return Color(
    0xFF000000 | int.parse(value ?? cardPalette.first.substring(1), radix: 16),
  );
}

String hexOf(Color color) =>
    '#${(color.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0').toUpperCase()}';

class MemberCard {
  const MemberCard({
    required this.id,
    required this.name,
    this.note,
    required this.number,
    required this.format,
    required this.color,
    this.favorite = false,
    this.sortOrder = 0,
    this.category = CardCategory.other,
  });

  final String id;
  final String name;
  final String? note;
  final String number;
  final CodeFormat format;
  final Color color;
  final bool favorite;
  final int sortOrder;
  final CardCategory category;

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

  /// The pattern on the face; the same on every device.
  CardDesign get design =>
      CardDesign.values[id.codeUnits.fold(0, (a, b) => a + b) %
          CardDesign.values.length];

  MemberCard copyWith({String? number, bool? favorite, int? sortOrder}) =>
      MemberCard(
        id: id,
        name: name,
        note: note,
        number: number ?? this.number,
        format: format,
        color: color,
        favorite: favorite ?? this.favorite,
        sortOrder: sortOrder ?? this.sortOrder,
        category: category,
      );
}

/// The list order: favourites first, then the manual order.
int compareCards(MemberCard a, MemberCard b) => a.favorite == b.favorite
    ? a.sortOrder.compareTo(b.sortOrder)
    : (a.favorite ? -1 : 1);

MemberCard memberCardOf(api.MemberCard c) => MemberCard(
  id: c.id,
  name: c.name,
  note: c.note,
  number: c.cardNumber,
  format: switch (c.codeFormat) {
    api.MemberCardFormat.QR => CodeFormat.qr,
    api.MemberCardFormat.CODE128 => CodeFormat.code128,
    api.MemberCardFormat.EAN13 => CodeFormat.ean13,
    _ => CodeFormat.code39,
  },
  color: colorOfHex(c.color),
  favorite: c.isFavorite,
  sortOrder: c.sortOrder,
  category:
      CardCategory.values.asNameMap()[c.category.name.toLowerCase()] ??
      CardCategory.other,
);

String? validateCardName(String name) {
  final trimmed = name.trim();
  if (trimmed.isEmpty) return CardError.required;
  if (trimmed.length > maxCardNameLength) return CardError.tooLong;
  return null;
}

String? validateCardNote(String note) =>
    note.trim().length > maxCardNoteLength ? CardError.tooLong : null;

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
    case CodeFormat.qr:
    case CodeFormat.code128:
      if (!RegExp(r'^[\x20-\x7E]+$').hasMatch(value)) return CardError.charset;
    case CodeFormat.code39:
      if (!RegExp(r'^[0-9A-Z\-. $/+%]+$').hasMatch(value)) {
        return CardError.charset;
      }
    case CodeFormat.ean13:
      if (!RegExp(r'^\d{13}$').hasMatch(value)) return CardError.ean13Length;
      if (ean13CheckDigit(value) != value.codeUnitAt(12) - 0x30) {
        return CardError.checkDigit;
      }
  }
  return null;
}
