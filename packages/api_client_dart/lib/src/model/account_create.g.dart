// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'account_create.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$AccountCreate extends AccountCreate {
  @override
  final String name;
  @override
  final AccountType? type;
  @override
  final String? institutionCode;
  @override
  final String? institutionName;
  @override
  final Currency? currency;
  @override
  final bool? isBudgeted;
  @override
  final String? parentAccountId;
  @override
  final String? color;
  @override
  final int? openingBalanceMinor;

  factory _$AccountCreate([void Function(AccountCreateBuilder)? updates]) =>
      (AccountCreateBuilder()..update(updates))._build();

  _$AccountCreate._(
      {required this.name,
      this.type,
      this.institutionCode,
      this.institutionName,
      this.currency,
      this.isBudgeted,
      this.parentAccountId,
      this.color,
      this.openingBalanceMinor})
      : super._();
  @override
  AccountCreate rebuild(void Function(AccountCreateBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  AccountCreateBuilder toBuilder() => AccountCreateBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is AccountCreate &&
        name == other.name &&
        type == other.type &&
        institutionCode == other.institutionCode &&
        institutionName == other.institutionName &&
        currency == other.currency &&
        isBudgeted == other.isBudgeted &&
        parentAccountId == other.parentAccountId &&
        color == other.color &&
        openingBalanceMinor == other.openingBalanceMinor;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, name.hashCode);
    _$hash = $jc(_$hash, type.hashCode);
    _$hash = $jc(_$hash, institutionCode.hashCode);
    _$hash = $jc(_$hash, institutionName.hashCode);
    _$hash = $jc(_$hash, currency.hashCode);
    _$hash = $jc(_$hash, isBudgeted.hashCode);
    _$hash = $jc(_$hash, parentAccountId.hashCode);
    _$hash = $jc(_$hash, color.hashCode);
    _$hash = $jc(_$hash, openingBalanceMinor.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'AccountCreate')
          ..add('name', name)
          ..add('type', type)
          ..add('institutionCode', institutionCode)
          ..add('institutionName', institutionName)
          ..add('currency', currency)
          ..add('isBudgeted', isBudgeted)
          ..add('parentAccountId', parentAccountId)
          ..add('color', color)
          ..add('openingBalanceMinor', openingBalanceMinor))
        .toString();
  }
}

class AccountCreateBuilder
    implements Builder<AccountCreate, AccountCreateBuilder> {
  _$AccountCreate? _$v;

  String? _name;
  String? get name => _$this._name;
  set name(String? name) => _$this._name = name;

  AccountType? _type;
  AccountType? get type => _$this._type;
  set type(AccountType? type) => _$this._type = type;

  String? _institutionCode;
  String? get institutionCode => _$this._institutionCode;
  set institutionCode(String? institutionCode) =>
      _$this._institutionCode = institutionCode;

  String? _institutionName;
  String? get institutionName => _$this._institutionName;
  set institutionName(String? institutionName) =>
      _$this._institutionName = institutionName;

  Currency? _currency;
  Currency? get currency => _$this._currency;
  set currency(Currency? currency) => _$this._currency = currency;

  bool? _isBudgeted;
  bool? get isBudgeted => _$this._isBudgeted;
  set isBudgeted(bool? isBudgeted) => _$this._isBudgeted = isBudgeted;

  String? _parentAccountId;
  String? get parentAccountId => _$this._parentAccountId;
  set parentAccountId(String? parentAccountId) =>
      _$this._parentAccountId = parentAccountId;

  String? _color;
  String? get color => _$this._color;
  set color(String? color) => _$this._color = color;

  int? _openingBalanceMinor;
  int? get openingBalanceMinor => _$this._openingBalanceMinor;
  set openingBalanceMinor(int? openingBalanceMinor) =>
      _$this._openingBalanceMinor = openingBalanceMinor;

  AccountCreateBuilder() {
    AccountCreate._defaults(this);
  }

  AccountCreateBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _name = $v.name;
      _type = $v.type;
      _institutionCode = $v.institutionCode;
      _institutionName = $v.institutionName;
      _currency = $v.currency;
      _isBudgeted = $v.isBudgeted;
      _parentAccountId = $v.parentAccountId;
      _color = $v.color;
      _openingBalanceMinor = $v.openingBalanceMinor;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(AccountCreate other) {
    _$v = other as _$AccountCreate;
  }

  @override
  void update(void Function(AccountCreateBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  AccountCreate build() => _build();

  _$AccountCreate _build() {
    final _$result = _$v ??
        _$AccountCreate._(
          name: BuiltValueNullFieldError.checkNotNull(
              name, r'AccountCreate', 'name'),
          type: type,
          institutionCode: institutionCode,
          institutionName: institutionName,
          currency: currency,
          isBudgeted: isBudgeted,
          parentAccountId: parentAccountId,
          color: color,
          openingBalanceMinor: openingBalanceMinor,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
