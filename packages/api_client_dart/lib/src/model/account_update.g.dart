// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'account_update.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$AccountUpdate extends AccountUpdate {
  @override
  final int version;
  @override
  final String? name;
  @override
  final String? color;
  @override
  final String? institutionCode;
  @override
  final String? institutionName;
  @override
  final String? cardDesign;
  @override
  final int? sortOrder;
  @override
  final bool? isBudgeted;

  factory _$AccountUpdate([void Function(AccountUpdateBuilder)? updates]) =>
      (AccountUpdateBuilder()..update(updates))._build();

  _$AccountUpdate._(
      {required this.version,
      this.name,
      this.color,
      this.institutionCode,
      this.institutionName,
      this.cardDesign,
      this.sortOrder,
      this.isBudgeted})
      : super._();
  @override
  AccountUpdate rebuild(void Function(AccountUpdateBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  AccountUpdateBuilder toBuilder() => AccountUpdateBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is AccountUpdate &&
        version == other.version &&
        name == other.name &&
        color == other.color &&
        institutionCode == other.institutionCode &&
        institutionName == other.institutionName &&
        cardDesign == other.cardDesign &&
        sortOrder == other.sortOrder &&
        isBudgeted == other.isBudgeted;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, version.hashCode);
    _$hash = $jc(_$hash, name.hashCode);
    _$hash = $jc(_$hash, color.hashCode);
    _$hash = $jc(_$hash, institutionCode.hashCode);
    _$hash = $jc(_$hash, institutionName.hashCode);
    _$hash = $jc(_$hash, cardDesign.hashCode);
    _$hash = $jc(_$hash, sortOrder.hashCode);
    _$hash = $jc(_$hash, isBudgeted.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'AccountUpdate')
          ..add('version', version)
          ..add('name', name)
          ..add('color', color)
          ..add('institutionCode', institutionCode)
          ..add('institutionName', institutionName)
          ..add('cardDesign', cardDesign)
          ..add('sortOrder', sortOrder)
          ..add('isBudgeted', isBudgeted))
        .toString();
  }
}

class AccountUpdateBuilder
    implements Builder<AccountUpdate, AccountUpdateBuilder> {
  _$AccountUpdate? _$v;

  int? _version;
  int? get version => _$this._version;
  set version(int? version) => _$this._version = version;

  String? _name;
  String? get name => _$this._name;
  set name(String? name) => _$this._name = name;

  String? _color;
  String? get color => _$this._color;
  set color(String? color) => _$this._color = color;

  String? _institutionCode;
  String? get institutionCode => _$this._institutionCode;
  set institutionCode(String? institutionCode) =>
      _$this._institutionCode = institutionCode;

  String? _institutionName;
  String? get institutionName => _$this._institutionName;
  set institutionName(String? institutionName) =>
      _$this._institutionName = institutionName;

  String? _cardDesign;
  String? get cardDesign => _$this._cardDesign;
  set cardDesign(String? cardDesign) => _$this._cardDesign = cardDesign;

  int? _sortOrder;
  int? get sortOrder => _$this._sortOrder;
  set sortOrder(int? sortOrder) => _$this._sortOrder = sortOrder;

  bool? _isBudgeted;
  bool? get isBudgeted => _$this._isBudgeted;
  set isBudgeted(bool? isBudgeted) => _$this._isBudgeted = isBudgeted;

  AccountUpdateBuilder() {
    AccountUpdate._defaults(this);
  }

  AccountUpdateBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _version = $v.version;
      _name = $v.name;
      _color = $v.color;
      _institutionCode = $v.institutionCode;
      _institutionName = $v.institutionName;
      _cardDesign = $v.cardDesign;
      _sortOrder = $v.sortOrder;
      _isBudgeted = $v.isBudgeted;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(AccountUpdate other) {
    _$v = other as _$AccountUpdate;
  }

  @override
  void update(void Function(AccountUpdateBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  AccountUpdate build() => _build();

  _$AccountUpdate _build() {
    final _$result = _$v ??
        _$AccountUpdate._(
          version: BuiltValueNullFieldError.checkNotNull(
              version, r'AccountUpdate', 'version'),
          name: name,
          color: color,
          institutionCode: institutionCode,
          institutionName: institutionName,
          cardDesign: cardDesign,
          sortOrder: sortOrder,
          isBudgeted: isBudgeted,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
