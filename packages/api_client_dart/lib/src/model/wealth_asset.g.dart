// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'wealth_asset.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$WealthAsset extends WealthAsset {
  @override
  final String id;
  @override
  final AssetClass assetClass;
  @override
  final String name;
  @override
  final String? symbol;
  @override
  final Currency quoteCurrency;
  @override
  final Money value;
  @override
  final Money? unrealizedPnl;
  @override
  final String? unrealizedPnlPct;

  factory _$WealthAsset([void Function(WealthAssetBuilder)? updates]) =>
      (WealthAssetBuilder()..update(updates))._build();

  _$WealthAsset._(
      {required this.id,
      required this.assetClass,
      required this.name,
      this.symbol,
      required this.quoteCurrency,
      required this.value,
      this.unrealizedPnl,
      this.unrealizedPnlPct})
      : super._();
  @override
  WealthAsset rebuild(void Function(WealthAssetBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  WealthAssetBuilder toBuilder() => WealthAssetBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is WealthAsset &&
        id == other.id &&
        assetClass == other.assetClass &&
        name == other.name &&
        symbol == other.symbol &&
        quoteCurrency == other.quoteCurrency &&
        value == other.value &&
        unrealizedPnl == other.unrealizedPnl &&
        unrealizedPnlPct == other.unrealizedPnlPct;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, assetClass.hashCode);
    _$hash = $jc(_$hash, name.hashCode);
    _$hash = $jc(_$hash, symbol.hashCode);
    _$hash = $jc(_$hash, quoteCurrency.hashCode);
    _$hash = $jc(_$hash, value.hashCode);
    _$hash = $jc(_$hash, unrealizedPnl.hashCode);
    _$hash = $jc(_$hash, unrealizedPnlPct.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'WealthAsset')
          ..add('id', id)
          ..add('assetClass', assetClass)
          ..add('name', name)
          ..add('symbol', symbol)
          ..add('quoteCurrency', quoteCurrency)
          ..add('value', value)
          ..add('unrealizedPnl', unrealizedPnl)
          ..add('unrealizedPnlPct', unrealizedPnlPct))
        .toString();
  }
}

class WealthAssetBuilder implements Builder<WealthAsset, WealthAssetBuilder> {
  _$WealthAsset? _$v;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  AssetClass? _assetClass;
  AssetClass? get assetClass => _$this._assetClass;
  set assetClass(AssetClass? assetClass) => _$this._assetClass = assetClass;

  String? _name;
  String? get name => _$this._name;
  set name(String? name) => _$this._name = name;

  String? _symbol;
  String? get symbol => _$this._symbol;
  set symbol(String? symbol) => _$this._symbol = symbol;

  Currency? _quoteCurrency;
  Currency? get quoteCurrency => _$this._quoteCurrency;
  set quoteCurrency(Currency? quoteCurrency) =>
      _$this._quoteCurrency = quoteCurrency;

  MoneyBuilder? _value;
  MoneyBuilder get value => _$this._value ??= MoneyBuilder();
  set value(MoneyBuilder? value) => _$this._value = value;

  MoneyBuilder? _unrealizedPnl;
  MoneyBuilder get unrealizedPnl => _$this._unrealizedPnl ??= MoneyBuilder();
  set unrealizedPnl(MoneyBuilder? unrealizedPnl) =>
      _$this._unrealizedPnl = unrealizedPnl;

  String? _unrealizedPnlPct;
  String? get unrealizedPnlPct => _$this._unrealizedPnlPct;
  set unrealizedPnlPct(String? unrealizedPnlPct) =>
      _$this._unrealizedPnlPct = unrealizedPnlPct;

  WealthAssetBuilder() {
    WealthAsset._defaults(this);
  }

  WealthAssetBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _id = $v.id;
      _assetClass = $v.assetClass;
      _name = $v.name;
      _symbol = $v.symbol;
      _quoteCurrency = $v.quoteCurrency;
      _value = $v.value.toBuilder();
      _unrealizedPnl = $v.unrealizedPnl?.toBuilder();
      _unrealizedPnlPct = $v.unrealizedPnlPct;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(WealthAsset other) {
    _$v = other as _$WealthAsset;
  }

  @override
  void update(void Function(WealthAssetBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  WealthAsset build() => _build();

  _$WealthAsset _build() {
    _$WealthAsset _$result;
    try {
      _$result = _$v ??
          _$WealthAsset._(
            id: BuiltValueNullFieldError.checkNotNull(id, r'WealthAsset', 'id'),
            assetClass: BuiltValueNullFieldError.checkNotNull(
                assetClass, r'WealthAsset', 'assetClass'),
            name: BuiltValueNullFieldError.checkNotNull(
                name, r'WealthAsset', 'name'),
            symbol: symbol,
            quoteCurrency: BuiltValueNullFieldError.checkNotNull(
                quoteCurrency, r'WealthAsset', 'quoteCurrency'),
            value: value.build(),
            unrealizedPnl: _unrealizedPnl?.build(),
            unrealizedPnlPct: unrealizedPnlPct,
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'value';
        value.build();
        _$failedField = 'unrealizedPnl';
        _unrealizedPnl?.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'WealthAsset', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
