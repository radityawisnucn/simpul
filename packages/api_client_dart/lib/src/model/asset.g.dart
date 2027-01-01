// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'asset.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$Asset extends Asset {
  @override
  final bool followsMarket;
  @override
  final String id;
  @override
  final AssetClass assetClass;
  @override
  final String name;
  @override
  final String? symbol;
  @override
  final String quantity;
  @override
  final String? avgBuyPrice;
  @override
  final String currentPrice;
  @override
  final Currency quoteCurrency;
  @override
  final Date? maturityDate;
  @override
  final String? interestRatePct;
  @override
  final String? note;
  @override
  final DateTime priceUpdatedAt;
  @override
  final bool isArchived;
  @override
  final int version;
  @override
  final DateTime createdAt;
  @override
  final Money value;
  @override
  final Money? cost;
  @override
  final Money? unrealizedPnl;
  @override
  final String? unrealizedPnlPct;

  factory _$Asset([void Function(AssetBuilder)? updates]) =>
      (AssetBuilder()..update(updates))._build();

  _$Asset._(
      {required this.followsMarket,
      required this.id,
      required this.assetClass,
      required this.name,
      this.symbol,
      required this.quantity,
      this.avgBuyPrice,
      required this.currentPrice,
      required this.quoteCurrency,
      this.maturityDate,
      this.interestRatePct,
      this.note,
      required this.priceUpdatedAt,
      required this.isArchived,
      required this.version,
      required this.createdAt,
      required this.value,
      this.cost,
      this.unrealizedPnl,
      this.unrealizedPnlPct})
      : super._();
  @override
  Asset rebuild(void Function(AssetBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  AssetBuilder toBuilder() => AssetBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is Asset &&
        followsMarket == other.followsMarket &&
        id == other.id &&
        assetClass == other.assetClass &&
        name == other.name &&
        symbol == other.symbol &&
        quantity == other.quantity &&
        avgBuyPrice == other.avgBuyPrice &&
        currentPrice == other.currentPrice &&
        quoteCurrency == other.quoteCurrency &&
        maturityDate == other.maturityDate &&
        interestRatePct == other.interestRatePct &&
        note == other.note &&
        priceUpdatedAt == other.priceUpdatedAt &&
        isArchived == other.isArchived &&
        version == other.version &&
        createdAt == other.createdAt &&
        value == other.value &&
        cost == other.cost &&
        unrealizedPnl == other.unrealizedPnl &&
        unrealizedPnlPct == other.unrealizedPnlPct;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, followsMarket.hashCode);
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, assetClass.hashCode);
    _$hash = $jc(_$hash, name.hashCode);
    _$hash = $jc(_$hash, symbol.hashCode);
    _$hash = $jc(_$hash, quantity.hashCode);
    _$hash = $jc(_$hash, avgBuyPrice.hashCode);
    _$hash = $jc(_$hash, currentPrice.hashCode);
    _$hash = $jc(_$hash, quoteCurrency.hashCode);
    _$hash = $jc(_$hash, maturityDate.hashCode);
    _$hash = $jc(_$hash, interestRatePct.hashCode);
    _$hash = $jc(_$hash, note.hashCode);
    _$hash = $jc(_$hash, priceUpdatedAt.hashCode);
    _$hash = $jc(_$hash, isArchived.hashCode);
    _$hash = $jc(_$hash, version.hashCode);
    _$hash = $jc(_$hash, createdAt.hashCode);
    _$hash = $jc(_$hash, value.hashCode);
    _$hash = $jc(_$hash, cost.hashCode);
    _$hash = $jc(_$hash, unrealizedPnl.hashCode);
    _$hash = $jc(_$hash, unrealizedPnlPct.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'Asset')
          ..add('followsMarket', followsMarket)
          ..add('id', id)
          ..add('assetClass', assetClass)
          ..add('name', name)
          ..add('symbol', symbol)
          ..add('quantity', quantity)
          ..add('avgBuyPrice', avgBuyPrice)
          ..add('currentPrice', currentPrice)
          ..add('quoteCurrency', quoteCurrency)
          ..add('maturityDate', maturityDate)
          ..add('interestRatePct', interestRatePct)
          ..add('note', note)
          ..add('priceUpdatedAt', priceUpdatedAt)
          ..add('isArchived', isArchived)
          ..add('version', version)
          ..add('createdAt', createdAt)
          ..add('value', value)
          ..add('cost', cost)
          ..add('unrealizedPnl', unrealizedPnl)
          ..add('unrealizedPnlPct', unrealizedPnlPct))
        .toString();
  }
}

class AssetBuilder implements Builder<Asset, AssetBuilder> {
  _$Asset? _$v;

  bool? _followsMarket;
  bool? get followsMarket => _$this._followsMarket;
  set followsMarket(bool? followsMarket) =>
      _$this._followsMarket = followsMarket;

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

  String? _quantity;
  String? get quantity => _$this._quantity;
  set quantity(String? quantity) => _$this._quantity = quantity;

  String? _avgBuyPrice;
  String? get avgBuyPrice => _$this._avgBuyPrice;
  set avgBuyPrice(String? avgBuyPrice) => _$this._avgBuyPrice = avgBuyPrice;

  String? _currentPrice;
  String? get currentPrice => _$this._currentPrice;
  set currentPrice(String? currentPrice) => _$this._currentPrice = currentPrice;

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

  DateTime? _priceUpdatedAt;
  DateTime? get priceUpdatedAt => _$this._priceUpdatedAt;
  set priceUpdatedAt(DateTime? priceUpdatedAt) =>
      _$this._priceUpdatedAt = priceUpdatedAt;

  bool? _isArchived;
  bool? get isArchived => _$this._isArchived;
  set isArchived(bool? isArchived) => _$this._isArchived = isArchived;

  int? _version;
  int? get version => _$this._version;
  set version(int? version) => _$this._version = version;

  DateTime? _createdAt;
  DateTime? get createdAt => _$this._createdAt;
  set createdAt(DateTime? createdAt) => _$this._createdAt = createdAt;

  MoneyBuilder? _value;
  MoneyBuilder get value => _$this._value ??= MoneyBuilder();
  set value(MoneyBuilder? value) => _$this._value = value;

  MoneyBuilder? _cost;
  MoneyBuilder get cost => _$this._cost ??= MoneyBuilder();
  set cost(MoneyBuilder? cost) => _$this._cost = cost;

  MoneyBuilder? _unrealizedPnl;
  MoneyBuilder get unrealizedPnl => _$this._unrealizedPnl ??= MoneyBuilder();
  set unrealizedPnl(MoneyBuilder? unrealizedPnl) =>
      _$this._unrealizedPnl = unrealizedPnl;

  String? _unrealizedPnlPct;
  String? get unrealizedPnlPct => _$this._unrealizedPnlPct;
  set unrealizedPnlPct(String? unrealizedPnlPct) =>
      _$this._unrealizedPnlPct = unrealizedPnlPct;

  AssetBuilder() {
    Asset._defaults(this);
  }

  AssetBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _followsMarket = $v.followsMarket;
      _id = $v.id;
      _assetClass = $v.assetClass;
      _name = $v.name;
      _symbol = $v.symbol;
      _quantity = $v.quantity;
      _avgBuyPrice = $v.avgBuyPrice;
      _currentPrice = $v.currentPrice;
      _quoteCurrency = $v.quoteCurrency;
      _maturityDate = $v.maturityDate;
      _interestRatePct = $v.interestRatePct;
      _note = $v.note;
      _priceUpdatedAt = $v.priceUpdatedAt;
      _isArchived = $v.isArchived;
      _version = $v.version;
      _createdAt = $v.createdAt;
      _value = $v.value.toBuilder();
      _cost = $v.cost?.toBuilder();
      _unrealizedPnl = $v.unrealizedPnl?.toBuilder();
      _unrealizedPnlPct = $v.unrealizedPnlPct;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(Asset other) {
    _$v = other as _$Asset;
  }

  @override
  void update(void Function(AssetBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  Asset build() => _build();

  _$Asset _build() {
    _$Asset _$result;
    try {
      _$result = _$v ??
          _$Asset._(
            followsMarket: BuiltValueNullFieldError.checkNotNull(
                followsMarket, r'Asset', 'followsMarket'),
            id: BuiltValueNullFieldError.checkNotNull(id, r'Asset', 'id'),
            assetClass: BuiltValueNullFieldError.checkNotNull(
                assetClass, r'Asset', 'assetClass'),
            name: BuiltValueNullFieldError.checkNotNull(name, r'Asset', 'name'),
            symbol: symbol,
            quantity: BuiltValueNullFieldError.checkNotNull(
                quantity, r'Asset', 'quantity'),
            avgBuyPrice: avgBuyPrice,
            currentPrice: BuiltValueNullFieldError.checkNotNull(
                currentPrice, r'Asset', 'currentPrice'),
            quoteCurrency: BuiltValueNullFieldError.checkNotNull(
                quoteCurrency, r'Asset', 'quoteCurrency'),
            maturityDate: maturityDate,
            interestRatePct: interestRatePct,
            note: note,
            priceUpdatedAt: BuiltValueNullFieldError.checkNotNull(
                priceUpdatedAt, r'Asset', 'priceUpdatedAt'),
            isArchived: BuiltValueNullFieldError.checkNotNull(
                isArchived, r'Asset', 'isArchived'),
            version: BuiltValueNullFieldError.checkNotNull(
                version, r'Asset', 'version'),
            createdAt: BuiltValueNullFieldError.checkNotNull(
                createdAt, r'Asset', 'createdAt'),
            value: value.build(),
            cost: _cost?.build(),
            unrealizedPnl: _unrealizedPnl?.build(),
            unrealizedPnlPct: unrealizedPnlPct,
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'value';
        value.build();
        _$failedField = 'cost';
        _cost?.build();
        _$failedField = 'unrealizedPnl';
        _unrealizedPnl?.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(r'Asset', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
