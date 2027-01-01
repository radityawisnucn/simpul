// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'market_price.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$MarketPrice extends MarketPrice {
  @override
  final String symbol;
  @override
  final String usd;
  @override
  final String idr;
  @override
  final String source_;
  @override
  final DateTime fetchedAt;
  @override
  final bool stale;

  factory _$MarketPrice([void Function(MarketPriceBuilder)? updates]) =>
      (MarketPriceBuilder()..update(updates))._build();

  _$MarketPrice._(
      {required this.symbol,
      required this.usd,
      required this.idr,
      required this.source_,
      required this.fetchedAt,
      required this.stale})
      : super._();
  @override
  MarketPrice rebuild(void Function(MarketPriceBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  MarketPriceBuilder toBuilder() => MarketPriceBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is MarketPrice &&
        symbol == other.symbol &&
        usd == other.usd &&
        idr == other.idr &&
        source_ == other.source_ &&
        fetchedAt == other.fetchedAt &&
        stale == other.stale;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, symbol.hashCode);
    _$hash = $jc(_$hash, usd.hashCode);
    _$hash = $jc(_$hash, idr.hashCode);
    _$hash = $jc(_$hash, source_.hashCode);
    _$hash = $jc(_$hash, fetchedAt.hashCode);
    _$hash = $jc(_$hash, stale.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'MarketPrice')
          ..add('symbol', symbol)
          ..add('usd', usd)
          ..add('idr', idr)
          ..add('source_', source_)
          ..add('fetchedAt', fetchedAt)
          ..add('stale', stale))
        .toString();
  }
}

class MarketPriceBuilder implements Builder<MarketPrice, MarketPriceBuilder> {
  _$MarketPrice? _$v;

  String? _symbol;
  String? get symbol => _$this._symbol;
  set symbol(String? symbol) => _$this._symbol = symbol;

  String? _usd;
  String? get usd => _$this._usd;
  set usd(String? usd) => _$this._usd = usd;

  String? _idr;
  String? get idr => _$this._idr;
  set idr(String? idr) => _$this._idr = idr;

  String? _source_;
  String? get source_ => _$this._source_;
  set source_(String? source_) => _$this._source_ = source_;

  DateTime? _fetchedAt;
  DateTime? get fetchedAt => _$this._fetchedAt;
  set fetchedAt(DateTime? fetchedAt) => _$this._fetchedAt = fetchedAt;

  bool? _stale;
  bool? get stale => _$this._stale;
  set stale(bool? stale) => _$this._stale = stale;

  MarketPriceBuilder() {
    MarketPrice._defaults(this);
  }

  MarketPriceBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _symbol = $v.symbol;
      _usd = $v.usd;
      _idr = $v.idr;
      _source_ = $v.source_;
      _fetchedAt = $v.fetchedAt;
      _stale = $v.stale;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(MarketPrice other) {
    _$v = other as _$MarketPrice;
  }

  @override
  void update(void Function(MarketPriceBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  MarketPrice build() => _build();

  _$MarketPrice _build() {
    final _$result = _$v ??
        _$MarketPrice._(
          symbol: BuiltValueNullFieldError.checkNotNull(
              symbol, r'MarketPrice', 'symbol'),
          usd:
              BuiltValueNullFieldError.checkNotNull(usd, r'MarketPrice', 'usd'),
          idr:
              BuiltValueNullFieldError.checkNotNull(idr, r'MarketPrice', 'idr'),
          source_: BuiltValueNullFieldError.checkNotNull(
              source_, r'MarketPrice', 'source_'),
          fetchedAt: BuiltValueNullFieldError.checkNotNull(
              fetchedAt, r'MarketPrice', 'fetchedAt'),
          stale: BuiltValueNullFieldError.checkNotNull(
              stale, r'MarketPrice', 'stale'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
