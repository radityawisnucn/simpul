// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'asset_update.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$AssetUpdate extends AssetUpdate {
  @override
  final int version;
  @override
  final String? name;
  @override
  final String? symbol;
  @override
  final String? quantity;
  @override
  final String? avgBuyPrice;
  @override
  final String? currentPrice;
  @override
  final bool? followsMarket;
  @override
  final Date? maturityDate;
  @override
  final String? interestRatePct;
  @override
  final String? note;

  factory _$AssetUpdate([void Function(AssetUpdateBuilder)? updates]) =>
      (AssetUpdateBuilder()..update(updates))._build();

  _$AssetUpdate._(
      {required this.version,
      this.name,
      this.symbol,
      this.quantity,
      this.avgBuyPrice,
      this.currentPrice,
      this.followsMarket,
      this.maturityDate,
      this.interestRatePct,
      this.note})
      : super._();
  @override
  AssetUpdate rebuild(void Function(AssetUpdateBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  AssetUpdateBuilder toBuilder() => AssetUpdateBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is AssetUpdate &&
        version == other.version &&
        name == other.name &&
        symbol == other.symbol &&
        quantity == other.quantity &&
        avgBuyPrice == other.avgBuyPrice &&
        currentPrice == other.currentPrice &&
        followsMarket == other.followsMarket &&
        maturityDate == other.maturityDate &&
        interestRatePct == other.interestRatePct &&
        note == other.note;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, version.hashCode);
    _$hash = $jc(_$hash, name.hashCode);
    _$hash = $jc(_$hash, symbol.hashCode);
    _$hash = $jc(_$hash, quantity.hashCode);
    _$hash = $jc(_$hash, avgBuyPrice.hashCode);
    _$hash = $jc(_$hash, currentPrice.hashCode);
    _$hash = $jc(_$hash, followsMarket.hashCode);
    _$hash = $jc(_$hash, maturityDate.hashCode);
    _$hash = $jc(_$hash, interestRatePct.hashCode);
    _$hash = $jc(_$hash, note.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'AssetUpdate')
          ..add('version', version)
          ..add('name', name)
          ..add('symbol', symbol)
          ..add('quantity', quantity)
          ..add('avgBuyPrice', avgBuyPrice)
          ..add('currentPrice', currentPrice)
          ..add('followsMarket', followsMarket)
          ..add('maturityDate', maturityDate)
          ..add('interestRatePct', interestRatePct)
          ..add('note', note))
        .toString();
  }
}

class AssetUpdateBuilder implements Builder<AssetUpdate, AssetUpdateBuilder> {
  _$AssetUpdate? _$v;

  int? _version;
  int? get version => _$this._version;
  set version(int? version) => _$this._version = version;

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

  AssetUpdateBuilder() {
    AssetUpdate._defaults(this);
  }

  AssetUpdateBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _version = $v.version;
      _name = $v.name;
      _symbol = $v.symbol;
      _quantity = $v.quantity;
      _avgBuyPrice = $v.avgBuyPrice;
      _currentPrice = $v.currentPrice;
      _followsMarket = $v.followsMarket;
      _maturityDate = $v.maturityDate;
      _interestRatePct = $v.interestRatePct;
      _note = $v.note;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(AssetUpdate other) {
    _$v = other as _$AssetUpdate;
  }

  @override
  void update(void Function(AssetUpdateBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  AssetUpdate build() => _build();

  _$AssetUpdate _build() {
    final _$result = _$v ??
        _$AssetUpdate._(
          version: BuiltValueNullFieldError.checkNotNull(
              version, r'AssetUpdate', 'version'),
          name: name,
          symbol: symbol,
          quantity: quantity,
          avgBuyPrice: avgBuyPrice,
          currentPrice: currentPrice,
          followsMarket: followsMarket,
          maturityDate: maturityDate,
          interestRatePct: interestRatePct,
          note: note,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
