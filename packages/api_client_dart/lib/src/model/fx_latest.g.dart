// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'fx_latest.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const FxLatestBase_Enum _$fxLatestBaseEnum_USD =
    const FxLatestBase_Enum._('USD');

FxLatestBase_Enum _$fxLatestBaseEnumValueOf(String name) {
  switch (name) {
    case 'USD':
      return _$fxLatestBaseEnum_USD;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<FxLatestBase_Enum> _$fxLatestBaseEnumValues =
    BuiltSet<FxLatestBase_Enum>(const <FxLatestBase_Enum>[
  _$fxLatestBaseEnum_USD,
]);

const FxLatestQuoteEnum _$fxLatestQuoteEnum_IDR =
    const FxLatestQuoteEnum._('IDR');

FxLatestQuoteEnum _$fxLatestQuoteEnumValueOf(String name) {
  switch (name) {
    case 'IDR':
      return _$fxLatestQuoteEnum_IDR;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<FxLatestQuoteEnum> _$fxLatestQuoteEnumValues =
    BuiltSet<FxLatestQuoteEnum>(const <FxLatestQuoteEnum>[
  _$fxLatestQuoteEnum_IDR,
]);

Serializer<FxLatestBase_Enum> _$fxLatestBaseEnumSerializer =
    _$FxLatestBase_EnumSerializer();
Serializer<FxLatestQuoteEnum> _$fxLatestQuoteEnumSerializer =
    _$FxLatestQuoteEnumSerializer();

class _$FxLatestBase_EnumSerializer
    implements PrimitiveSerializer<FxLatestBase_Enum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'USD': 'USD',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'USD': 'USD',
  };

  @override
  final Iterable<Type> types = const <Type>[FxLatestBase_Enum];
  @override
  final String wireName = 'FxLatestBase_Enum';

  @override
  Object serialize(Serializers serializers, FxLatestBase_Enum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  FxLatestBase_Enum deserialize(Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      FxLatestBase_Enum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$FxLatestQuoteEnumSerializer
    implements PrimitiveSerializer<FxLatestQuoteEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'IDR': 'IDR',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'IDR': 'IDR',
  };

  @override
  final Iterable<Type> types = const <Type>[FxLatestQuoteEnum];
  @override
  final String wireName = 'FxLatestQuoteEnum';

  @override
  Object serialize(Serializers serializers, FxLatestQuoteEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  FxLatestQuoteEnum deserialize(Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      FxLatestQuoteEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$FxLatest extends FxLatest {
  @override
  final FxLatestBase_Enum base_;
  @override
  final FxLatestQuoteEnum quote;
  @override
  final String rate;
  @override
  final Date rateDate;
  @override
  final String source_;
  @override
  final DateTime fetchedAt;
  @override
  final bool stale;

  factory _$FxLatest([void Function(FxLatestBuilder)? updates]) =>
      (FxLatestBuilder()..update(updates))._build();

  _$FxLatest._(
      {required this.base_,
      required this.quote,
      required this.rate,
      required this.rateDate,
      required this.source_,
      required this.fetchedAt,
      required this.stale})
      : super._();
  @override
  FxLatest rebuild(void Function(FxLatestBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  FxLatestBuilder toBuilder() => FxLatestBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is FxLatest &&
        base_ == other.base_ &&
        quote == other.quote &&
        rate == other.rate &&
        rateDate == other.rateDate &&
        source_ == other.source_ &&
        fetchedAt == other.fetchedAt &&
        stale == other.stale;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, base_.hashCode);
    _$hash = $jc(_$hash, quote.hashCode);
    _$hash = $jc(_$hash, rate.hashCode);
    _$hash = $jc(_$hash, rateDate.hashCode);
    _$hash = $jc(_$hash, source_.hashCode);
    _$hash = $jc(_$hash, fetchedAt.hashCode);
    _$hash = $jc(_$hash, stale.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'FxLatest')
          ..add('base_', base_)
          ..add('quote', quote)
          ..add('rate', rate)
          ..add('rateDate', rateDate)
          ..add('source_', source_)
          ..add('fetchedAt', fetchedAt)
          ..add('stale', stale))
        .toString();
  }
}

class FxLatestBuilder implements Builder<FxLatest, FxLatestBuilder> {
  _$FxLatest? _$v;

  FxLatestBase_Enum? _base_;
  FxLatestBase_Enum? get base_ => _$this._base_;
  set base_(FxLatestBase_Enum? base_) => _$this._base_ = base_;

  FxLatestQuoteEnum? _quote;
  FxLatestQuoteEnum? get quote => _$this._quote;
  set quote(FxLatestQuoteEnum? quote) => _$this._quote = quote;

  String? _rate;
  String? get rate => _$this._rate;
  set rate(String? rate) => _$this._rate = rate;

  Date? _rateDate;
  Date? get rateDate => _$this._rateDate;
  set rateDate(Date? rateDate) => _$this._rateDate = rateDate;

  String? _source_;
  String? get source_ => _$this._source_;
  set source_(String? source_) => _$this._source_ = source_;

  DateTime? _fetchedAt;
  DateTime? get fetchedAt => _$this._fetchedAt;
  set fetchedAt(DateTime? fetchedAt) => _$this._fetchedAt = fetchedAt;

  bool? _stale;
  bool? get stale => _$this._stale;
  set stale(bool? stale) => _$this._stale = stale;

  FxLatestBuilder() {
    FxLatest._defaults(this);
  }

  FxLatestBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _base_ = $v.base_;
      _quote = $v.quote;
      _rate = $v.rate;
      _rateDate = $v.rateDate;
      _source_ = $v.source_;
      _fetchedAt = $v.fetchedAt;
      _stale = $v.stale;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(FxLatest other) {
    _$v = other as _$FxLatest;
  }

  @override
  void update(void Function(FxLatestBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  FxLatest build() => _build();

  _$FxLatest _build() {
    final _$result = _$v ??
        _$FxLatest._(
          base_: BuiltValueNullFieldError.checkNotNull(
              base_, r'FxLatest', 'base_'),
          quote: BuiltValueNullFieldError.checkNotNull(
              quote, r'FxLatest', 'quote'),
          rate:
              BuiltValueNullFieldError.checkNotNull(rate, r'FxLatest', 'rate'),
          rateDate: BuiltValueNullFieldError.checkNotNull(
              rateDate, r'FxLatest', 'rateDate'),
          source_: BuiltValueNullFieldError.checkNotNull(
              source_, r'FxLatest', 'source_'),
          fetchedAt: BuiltValueNullFieldError.checkNotNull(
              fetchedAt, r'FxLatest', 'fetchedAt'),
          stale: BuiltValueNullFieldError.checkNotNull(
              stale, r'FxLatest', 'stale'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
