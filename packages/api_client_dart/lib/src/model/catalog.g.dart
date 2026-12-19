// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'catalog.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$Catalog extends Catalog {
  @override
  final BuiltList<CatalogInstitution> institutions;
  @override
  final BuiltList<CatalogCategory> categories;
  @override
  final BuiltList<Currency> currencies;

  factory _$Catalog([void Function(CatalogBuilder)? updates]) =>
      (CatalogBuilder()..update(updates))._build();

  _$Catalog._(
      {required this.institutions,
      required this.categories,
      required this.currencies})
      : super._();
  @override
  Catalog rebuild(void Function(CatalogBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  CatalogBuilder toBuilder() => CatalogBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is Catalog &&
        institutions == other.institutions &&
        categories == other.categories &&
        currencies == other.currencies;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, institutions.hashCode);
    _$hash = $jc(_$hash, categories.hashCode);
    _$hash = $jc(_$hash, currencies.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'Catalog')
          ..add('institutions', institutions)
          ..add('categories', categories)
          ..add('currencies', currencies))
        .toString();
  }
}

class CatalogBuilder implements Builder<Catalog, CatalogBuilder> {
  _$Catalog? _$v;

  ListBuilder<CatalogInstitution>? _institutions;
  ListBuilder<CatalogInstitution> get institutions =>
      _$this._institutions ??= ListBuilder<CatalogInstitution>();
  set institutions(ListBuilder<CatalogInstitution>? institutions) =>
      _$this._institutions = institutions;

  ListBuilder<CatalogCategory>? _categories;
  ListBuilder<CatalogCategory> get categories =>
      _$this._categories ??= ListBuilder<CatalogCategory>();
  set categories(ListBuilder<CatalogCategory>? categories) =>
      _$this._categories = categories;

  ListBuilder<Currency>? _currencies;
  ListBuilder<Currency> get currencies =>
      _$this._currencies ??= ListBuilder<Currency>();
  set currencies(ListBuilder<Currency>? currencies) =>
      _$this._currencies = currencies;

  CatalogBuilder() {
    Catalog._defaults(this);
  }

  CatalogBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _institutions = $v.institutions.toBuilder();
      _categories = $v.categories.toBuilder();
      _currencies = $v.currencies.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(Catalog other) {
    _$v = other as _$Catalog;
  }

  @override
  void update(void Function(CatalogBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  Catalog build() => _build();

  _$Catalog _build() {
    _$Catalog _$result;
    try {
      _$result = _$v ??
          _$Catalog._(
            institutions: institutions.build(),
            categories: categories.build(),
            currencies: currencies.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'institutions';
        institutions.build();
        _$failedField = 'categories';
        categories.build();
        _$failedField = 'currencies';
        currencies.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'Catalog', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
