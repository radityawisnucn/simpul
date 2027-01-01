// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'member_card_create.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$MemberCardCreate extends MemberCardCreate {
  @override
  final String name;
  @override
  final String cardNumber;
  @override
  final MemberCardFormat? codeFormat;
  @override
  final MemberCardCategory? category;
  @override
  final String? color;
  @override
  final String? note;

  factory _$MemberCardCreate(
          [void Function(MemberCardCreateBuilder)? updates]) =>
      (MemberCardCreateBuilder()..update(updates))._build();

  _$MemberCardCreate._(
      {required this.name,
      required this.cardNumber,
      this.codeFormat,
      this.category,
      this.color,
      this.note})
      : super._();
  @override
  MemberCardCreate rebuild(void Function(MemberCardCreateBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  MemberCardCreateBuilder toBuilder() =>
      MemberCardCreateBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is MemberCardCreate &&
        name == other.name &&
        cardNumber == other.cardNumber &&
        codeFormat == other.codeFormat &&
        category == other.category &&
        color == other.color &&
        note == other.note;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, name.hashCode);
    _$hash = $jc(_$hash, cardNumber.hashCode);
    _$hash = $jc(_$hash, codeFormat.hashCode);
    _$hash = $jc(_$hash, category.hashCode);
    _$hash = $jc(_$hash, color.hashCode);
    _$hash = $jc(_$hash, note.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'MemberCardCreate')
          ..add('name', name)
          ..add('cardNumber', cardNumber)
          ..add('codeFormat', codeFormat)
          ..add('category', category)
          ..add('color', color)
          ..add('note', note))
        .toString();
  }
}

class MemberCardCreateBuilder
    implements Builder<MemberCardCreate, MemberCardCreateBuilder> {
  _$MemberCardCreate? _$v;

  String? _name;
  String? get name => _$this._name;
  set name(String? name) => _$this._name = name;

  String? _cardNumber;
  String? get cardNumber => _$this._cardNumber;
  set cardNumber(String? cardNumber) => _$this._cardNumber = cardNumber;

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

  MemberCardCreateBuilder() {
    MemberCardCreate._defaults(this);
  }

  MemberCardCreateBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _name = $v.name;
      _cardNumber = $v.cardNumber;
      _codeFormat = $v.codeFormat;
      _category = $v.category;
      _color = $v.color;
      _note = $v.note;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(MemberCardCreate other) {
    _$v = other as _$MemberCardCreate;
  }

  @override
  void update(void Function(MemberCardCreateBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  MemberCardCreate build() => _build();

  _$MemberCardCreate _build() {
    final _$result = _$v ??
        _$MemberCardCreate._(
          name: BuiltValueNullFieldError.checkNotNull(
              name, r'MemberCardCreate', 'name'),
          cardNumber: BuiltValueNullFieldError.checkNotNull(
              cardNumber, r'MemberCardCreate', 'cardNumber'),
          codeFormat: codeFormat,
          category: category,
          color: color,
          note: note,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
