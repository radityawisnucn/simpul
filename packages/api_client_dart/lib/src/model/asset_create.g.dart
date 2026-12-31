// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'asset_create.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$AssetCreate extends AssetCreate {
  @override
  final AssetClass assetClass;
  @override
  final String name;
  @override
  final String? symbol;
  @override
  final String? quantity;
  @override
  final String? avgBuyPrice;
  @override
  final String currentPrice;
  @override
  final bool? followsMarket;
  @override
  final Currency quoteCurrency;
  @override
  final Date? maturityDate;
  @override
  final String? interestRatePct;
  @override
  final String? note;

  factory _$AssetCreate([void Function(AssetCreateBuilder)? updates]) =>
      (AssetCreateBuilder()..update(updates))._build();

  _$AssetCreate._(
      {required this.assetClass,
      required this.name,
      this.symbol,
      this.quantity,
      this.avgBuyPrice,
      required this.currentPrice,
      this.followsMarket,
      required this.quoteCurrency,
      this.maturityDate,
      this.interestRatePct,
      this.note})
      : super._();
  @override
  AssetCreate rebuild(void Function(AssetCreateBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  AssetCreateBuilder toBuilder() => AssetCreateBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is AssetCreate &&
        assetClass == other.assetClass &&
        name == other.name &&
        symbol == other.symbol &&
        quantity == other.quantity &&
        avgBuyPrice == other.avgBuyPrice &&
        currentPrice == other.currentPrice &&
        followsMarket == other.followsMarket &&
        quoteCurrency == other.quoteCurrency &&
        maturityDate == other.maturityDate &&
        interestRatePct == other.interestRatePct &&
        note == other.note;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, assetClass.hashCode);
    _$hash = $jc(_$hash, name.hashCode);
    _$hash = $jc(_$hash, symbol.hashCode);
    _$hash = $jc(_$hash, quantity.hashCode);
    _$hash = $jc(_$hash, avgBuyPrice.hashCode);
    _$hash = $jc(_$hash, currentPrice.hashCode);
    _$hash = $jc(_$hash, followsMarket.hashCode);
    _$hash = $jc(_$hash, quoteCurrency.hashCode);
    _$hash = $jc(_$hash, maturityDate.hashCode);
    _$hash = $jc(_$hash, interestRatePct.hashCode);
    _$hash = $jc(_$hash, note.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'AssetCreate')
          ..add('assetClass', assetClass)
          ..add('name', name)
          ..add('symbol', symbol)
          ..add('quantity', quantity)
          ..add('avgBuyPrice', avgBuyPrice)
          ..add('currentPrice', currentPrice)
          ..add('followsMarket', followsMarket)
          ..add('quoteCurrency', quoteCurrency)
          ..add('maturityDate', maturityDate)
          ..add('interestRatePct', interestRatePct)
          ..add('note', note))
        .toString();
  }
}

class AssetCreateBuilder implements Builder<AssetCreate, AssetCreateBuilder> {
  _$AssetCreate? _$v;

  AssetClass? _assetClass;
  AssetClass? get assetClass => _$this._assetClass;
  set assetClass(AssetClass? assetClass) => _$this._assetClass = assetClass;

  String? _name;
  String? get name => _$this._name;
  set name(String? name) => _$this._name = name;

  String? _symbol;
  String? get symbol => _$this._symbol;
  set symbol(String? symbol) => _$this._symbol = symbol;

  String? _quantity;
  String? get quantity => _$this._quantity;
  set quantity(String? quantity) => _$this._quantity = quantity;

  String? _avgBuyPrice;
  String? get avgBuyPrice => _$this._avgBuyPrice;
  set avgBuyPrice(String? avgBuyPrice) => _$this._avgBuyPrice = avgBuyPrice;

  String? _currentPrice;
  String? get currentPrice => _$this._currentPrice;
  set currentPrice(String? currentPrice) => _$this._currentPrice = currentPrice;

  bool? _followsMarket;
  bool? get followsMarket => _$this._followsMarket;
  set followsMarket(bool? followsMarket) =>
      _$this._followsMarket = followsMarket;

  Currency? _quoteCurrency;
  Currency? get quoteCurrency => _$this._quoteCurrency;
  set quoteCurrency(Currency? quoteCurrency) =>
      _$this._quoteCurrency = quoteCurrency;

  Date? _maturityDate;
  Date? get maturityDate => _$this._maturityDate;
  set maturityDate(Date? maturityDate) => _$this._maturityDate = maturityDate;

  String? _interestRatePct;
  String? get interestRatePct => _$this._interestRatePct;
  set interestRatePct(String? interestRatePct) =>
      _$this._interestRatePct = interestRatePct;

  String? _note;
  String? get note => _$this._note;
  set note(String? note) => _$this._note = note;

  AssetCreateBuilder() {
    AssetCreate._defaults(this);
  }

  AssetCreateBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _assetClass = $v.assetClass;
      _name = $v.name;
      _symbol = $v.symbol;
      _quantity = $v.quantity;
      _avgBuyPrice = $v.avgBuyPrice;
      _currentPrice = $v.currentPrice;
      _followsMarket = $v.followsMarket;
      _quoteCurrency = $v.quoteCurrency;
      _maturityDate = $v.maturityDate;
      _interestRatePct = $v.interestRatePct;
      _note = $v.note;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(AssetCreate other) {
    _$v = other as _$AssetCreate;
  }

  @override
  void update(void Function(AssetCreateBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  AssetCreate build() => _build();

  _$AssetCreate _build() {
    final _$result = _$v ??
        _$AssetCreate._(
          assetClass: BuiltValueNullFieldError.checkNotNull(
              assetClass, r'AssetCreate', 'assetClass'),
          name: BuiltValueNullFieldError.checkNotNull(
              name, r'AssetCreate', 'name'),
          symbol: symbol,
          quantity: quantity,
          avgBuyPrice: avgBuyPrice,
          currentPrice: BuiltValueNullFieldError.checkNotNull(
              currentPrice, r'AssetCreate', 'currentPrice'),
          followsMarket: followsMarket,
          quoteCurrency: BuiltValueNullFieldError.checkNotNull(
              quoteCurrency, r'AssetCreate', 'quoteCurrency'),
          maturityDate: maturityDate,
          interestRatePct: interestRatePct,
          note: note,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
