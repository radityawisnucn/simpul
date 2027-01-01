// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'member_card_update.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$MemberCardUpdate extends MemberCardUpdate {
  @override
  final String? name;
  @override
  final String? cardNumber;
  @override
  final MemberCardFormat? codeFormat;
  @override
  final MemberCardCategory? category;
  @override
  final String? color;
  @override
  final String? note;
  @override
  final bool? isFavorite;
  @override
  final int? sortOrder;

  factory _$MemberCardUpdate(
          [void Function(MemberCardUpdateBuilder)? updates]) =>
      (MemberCardUpdateBuilder()..update(updates))._build();

  _$MemberCardUpdate._(
      {this.name,
      this.cardNumber,
      this.codeFormat,
      this.category,
      this.color,
      this.note,
      this.isFavorite,
      this.sortOrder})
      : super._();
  @override
  MemberCardUpdate rebuild(void Function(MemberCardUpdateBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  MemberCardUpdateBuilder toBuilder() =>
      MemberCardUpdateBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is MemberCardUpdate &&
        name == other.name &&
        cardNumber == other.cardNumber &&
        codeFormat == other.codeFormat &&
        category == other.category &&
        color == other.color &&
        note == other.note &&
        isFavorite == other.isFavorite &&
        sortOrder == other.sortOrder;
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
    _$hash = $jc(_$hash, isFavorite.hashCode);
    _$hash = $jc(_$hash, sortOrder.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'MemberCardUpdate')
          ..add('name', name)
          ..add('cardNumber', cardNumber)
          ..add('codeFormat', codeFormat)
          ..add('category', category)
          ..add('color', color)
          ..add('note', note)
          ..add('isFavorite', isFavorite)
          ..add('sortOrder', sortOrder))
        .toString();
  }
}

class MemberCardUpdateBuilder
    implements Builder<MemberCardUpdate, MemberCardUpdateBuilder> {
  _$MemberCardUpdate? _$v;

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

  bool? _isFavorite;
  bool? get isFavorite => _$this._isFavorite;
  set isFavorite(bool? isFavorite) => _$this._isFavorite = isFavorite;

  int? _sortOrder;
  int? get sortOrder => _$this._sortOrder;
  set sortOrder(int? sortOrder) => _$this._sortOrder = sortOrder;

  MemberCardUpdateBuilder() {
    MemberCardUpdate._defaults(this);
  }

  MemberCardUpdateBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _name = $v.name;
      _cardNumber = $v.cardNumber;
      _codeFormat = $v.codeFormat;
      _category = $v.category;
      _color = $v.color;
      _note = $v.note;
      _isFavorite = $v.isFavorite;
      _sortOrder = $v.sortOrder;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(MemberCardUpdate other) {
    _$v = other as _$MemberCardUpdate;
  }

  @override
  void update(void Function(MemberCardUpdateBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  MemberCardUpdate build() => _build();

  _$MemberCardUpdate _build() {
    final _$result = _$v ??
        _$MemberCardUpdate._(
          name: name,
          cardNumber: cardNumber,
          codeFormat: codeFormat,
          category: category,
          color: color,
          note: note,
          isFavorite: isFavorite,
          sortOrder: sortOrder,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
