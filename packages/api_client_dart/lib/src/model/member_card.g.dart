// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'member_card.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$MemberCard extends MemberCard {
  @override
  final String id;
  @override
  final String name;
  @override
  final String cardNumber;
  @override
  final String cardNumberLast4;
  @override
  final MemberCardFormat codeFormat;
  @override
  final MemberCardCategory category;
  @override
  final String color;
  @override
  final String? note;
  @override
  final bool isFavorite;
  @override
  final int sortOrder;
  @override
  final DateTime createdAt;
  @override
  final DateTime updatedAt;

  factory _$MemberCard([void Function(MemberCardBuilder)? updates]) =>
      (MemberCardBuilder()..update(updates))._build();

  _$MemberCard._(
      {required this.id,
      required this.name,
      required this.cardNumber,
      required this.cardNumberLast4,
      required this.codeFormat,
      required this.category,
      required this.color,
      this.note,
      required this.isFavorite,
      required this.sortOrder,
      required this.createdAt,
      required this.updatedAt})
      : super._();
  @override
  MemberCard rebuild(void Function(MemberCardBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  MemberCardBuilder toBuilder() => MemberCardBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is MemberCard &&
        id == other.id &&
        name == other.name &&
        cardNumber == other.cardNumber &&
        cardNumberLast4 == other.cardNumberLast4 &&
        codeFormat == other.codeFormat &&
        category == other.category &&
        color == other.color &&
        note == other.note &&
        isFavorite == other.isFavorite &&
        sortOrder == other.sortOrder &&
        createdAt == other.createdAt &&
        updatedAt == other.updatedAt;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, name.hashCode);
    _$hash = $jc(_$hash, cardNumber.hashCode);
    _$hash = $jc(_$hash, cardNumberLast4.hashCode);
    _$hash = $jc(_$hash, codeFormat.hashCode);
    _$hash = $jc(_$hash, category.hashCode);
    _$hash = $jc(_$hash, color.hashCode);
    _$hash = $jc(_$hash, note.hashCode);
    _$hash = $jc(_$hash, isFavorite.hashCode);
    _$hash = $jc(_$hash, sortOrder.hashCode);
    _$hash = $jc(_$hash, createdAt.hashCode);
    _$hash = $jc(_$hash, updatedAt.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'MemberCard')
          ..add('id', id)
          ..add('name', name)
          ..add('cardNumber', cardNumber)
          ..add('cardNumberLast4', cardNumberLast4)
          ..add('codeFormat', codeFormat)
          ..add('category', category)
          ..add('color', color)
          ..add('note', note)
          ..add('isFavorite', isFavorite)
          ..add('sortOrder', sortOrder)
          ..add('createdAt', createdAt)
          ..add('updatedAt', updatedAt))
        .toString();
  }
}

class MemberCardBuilder implements Builder<MemberCard, MemberCardBuilder> {
  _$MemberCard? _$v;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  String? _name;
  String? get name => _$this._name;
  set name(String? name) => _$this._name = name;

  String? _cardNumber;
  String? get cardNumber => _$this._cardNumber;
  set cardNumber(String? cardNumber) => _$this._cardNumber = cardNumber;

  String? _cardNumberLast4;
  String? get cardNumberLast4 => _$this._cardNumberLast4;
  set cardNumberLast4(String? cardNumberLast4) =>
      _$this._cardNumberLast4 = cardNumberLast4;

  MemberCardFormat? _codeFormat;
  MemberCardFormat? get codeFormat => _$this._codeFormat;
  set codeFormat(MemberCardFormat? codeFormat) =>
      _$this._codeFormat = codeFormat;

  MemberCardCategory? _category;
  MemberCardCategory? get category => _$this._category;
  set category(MemberCardCategory? category) => _$this._category = category;

  String? _color;
  String? get color => _$this._color;
  set color(String? color) => _$this._color = color;

  String? _note;
  String? get note => _$this._note;
  set note(String? note) => _$this._note = note;

  bool? _isFavorite;
  bool? get isFavorite => _$this._isFavorite;
  set isFavorite(bool? isFavorite) => _$this._isFavorite = isFavorite;

  int? _sortOrder;
  int? get sortOrder => _$this._sortOrder;
  set sortOrder(int? sortOrder) => _$this._sortOrder = sortOrder;

  DateTime? _createdAt;
  DateTime? get createdAt => _$this._createdAt;
  set createdAt(DateTime? createdAt) => _$this._createdAt = createdAt;

  DateTime? _updatedAt;
  DateTime? get updatedAt => _$this._updatedAt;
  set updatedAt(DateTime? updatedAt) => _$this._updatedAt = updatedAt;

  MemberCardBuilder() {
    MemberCard._defaults(this);
  }

  MemberCardBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _id = $v.id;
      _name = $v.name;
      _cardNumber = $v.cardNumber;
      _cardNumberLast4 = $v.cardNumberLast4;
      _codeFormat = $v.codeFormat;
      _category = $v.category;
      _color = $v.color;
      _note = $v.note;
      _isFavorite = $v.isFavorite;
      _sortOrder = $v.sortOrder;
      _createdAt = $v.createdAt;
      _updatedAt = $v.updatedAt;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(MemberCard other) {
    _$v = other as _$MemberCard;
  }

  @override
  void update(void Function(MemberCardBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  MemberCard build() => _build();

  _$MemberCard _build() {
    final _$result = _$v ??
        _$MemberCard._(
          id: BuiltValueNullFieldError.checkNotNull(id, r'MemberCard', 'id'),
          name: BuiltValueNullFieldError.checkNotNull(
              name, r'MemberCard', 'name'),
          cardNumber: BuiltValueNullFieldError.checkNotNull(
              cardNumber, r'MemberCard', 'cardNumber'),
          cardNumberLast4: BuiltValueNullFieldError.checkNotNull(
              cardNumberLast4, r'MemberCard', 'cardNumberLast4'),
          codeFormat: BuiltValueNullFieldError.checkNotNull(
              codeFormat, r'MemberCard', 'codeFormat'),
          category: BuiltValueNullFieldError.checkNotNull(
              category, r'MemberCard', 'category'),
          color: BuiltValueNullFieldError.checkNotNull(
              color, r'MemberCard', 'color'),
          note: note,
          isFavorite: BuiltValueNullFieldError.checkNotNull(
              isFavorite, r'MemberCard', 'isFavorite'),
          sortOrder: BuiltValueNullFieldError.checkNotNull(
              sortOrder, r'MemberCard', 'sortOrder'),
          createdAt: BuiltValueNullFieldError.checkNotNull(
              createdAt, r'MemberCard', 'createdAt'),
          updatedAt: BuiltValueNullFieldError.checkNotNull(
              updatedAt, r'MemberCard', 'updatedAt'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
