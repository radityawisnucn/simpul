// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'catalog_institution.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$CatalogInstitution extends CatalogInstitution {
  @override
  final String code;
  @override
  final String name;
  @override
  final AccountType type;
  @override
  final Currency currency;
  @override
  final bool budgeted;

  factory _$CatalogInstitution(
          [void Function(CatalogInstitutionBuilder)? updates]) =>
      (CatalogInstitutionBuilder()..update(updates))._build();

  _$CatalogInstitution._(
      {required this.code,
      required this.name,
      required this.type,
      required this.currency,
      required this.budgeted})
      : super._();
  @override
  CatalogInstitution rebuild(
          void Function(CatalogInstitutionBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  CatalogInstitutionBuilder toBuilder() =>
      CatalogInstitutionBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is CatalogInstitution &&
        code == other.code &&
        name == other.name &&
        type == other.type &&
        currency == other.currency &&
        budgeted == other.budgeted;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, code.hashCode);
    _$hash = $jc(_$hash, name.hashCode);
    _$hash = $jc(_$hash, type.hashCode);
    _$hash = $jc(_$hash, currency.hashCode);
    _$hash = $jc(_$hash, budgeted.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'CatalogInstitution')
          ..add('code', code)
          ..add('name', name)
          ..add('type', type)
          ..add('currency', currency)
          ..add('budgeted', budgeted))
        .toString();
  }
}

class CatalogInstitutionBuilder
    implements Builder<CatalogInstitution, CatalogInstitutionBuilder> {
  _$CatalogInstitution? _$v;

  String? _code;
  String? get code => _$this._code;
  set code(String? code) => _$this._code = code;

  String? _name;
  String? get name => _$this._name;
  set name(String? name) => _$this._name = name;

  AccountType? _type;
  AccountType? get type => _$this._type;
  set type(AccountType? type) => _$this._type = type;

  Currency? _currency;
  Currency? get currency => _$this._currency;
  set currency(Currency? currency) => _$this._currency = currency;

  bool? _budgeted;
  bool? get budgeted => _$this._budgeted;
  set budgeted(bool? budgeted) => _$this._budgeted = budgeted;

  CatalogInstitutionBuilder() {
    CatalogInstitution._defaults(this);
  }

  CatalogInstitutionBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _code = $v.code;
      _name = $v.name;
      _type = $v.type;
      _currency = $v.currency;
      _budgeted = $v.budgeted;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(CatalogInstitution other) {
    _$v = other as _$CatalogInstitution;
  }

  @override
  void update(void Function(CatalogInstitutionBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  CatalogInstitution build() => _build();

  _$CatalogInstitution _build() {
    final _$result = _$v ??
        _$CatalogInstitution._(
          code: BuiltValueNullFieldError.checkNotNull(
              code, r'CatalogInstitution', 'code'),
          name: BuiltValueNullFieldError.checkNotNull(
              name, r'CatalogInstitution', 'name'),
          type: BuiltValueNullFieldError.checkNotNull(
              type, r'CatalogInstitution', 'type'),
          currency: BuiltValueNullFieldError.checkNotNull(
              currency, r'CatalogInstitution', 'currency'),
          budgeted: BuiltValueNullFieldError.checkNotNull(
              budgeted, r'CatalogInstitution', 'budgeted'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
