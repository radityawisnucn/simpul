// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'report_cashflow.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const ReportCashflowGranularityEnum _$reportCashflowGranularityEnum_day =
    const ReportCashflowGranularityEnum._('day');
const ReportCashflowGranularityEnum _$reportCashflowGranularityEnum_week =
    const ReportCashflowGranularityEnum._('week');
const ReportCashflowGranularityEnum _$reportCashflowGranularityEnum_month =
    const ReportCashflowGranularityEnum._('month');

ReportCashflowGranularityEnum _$reportCashflowGranularityEnumValueOf(
    String name) {
  switch (name) {
    case 'day':
      return _$reportCashflowGranularityEnum_day;
    case 'week':
      return _$reportCashflowGranularityEnum_week;
    case 'month':
      return _$reportCashflowGranularityEnum_month;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<ReportCashflowGranularityEnum>
    _$reportCashflowGranularityEnumValues = BuiltSet<
        ReportCashflowGranularityEnum>(const <ReportCashflowGranularityEnum>[
  _$reportCashflowGranularityEnum_day,
  _$reportCashflowGranularityEnum_week,
  _$reportCashflowGranularityEnum_month,
]);

Serializer<ReportCashflowGranularityEnum>
    _$reportCashflowGranularityEnumSerializer =
    _$ReportCashflowGranularityEnumSerializer();

class _$ReportCashflowGranularityEnumSerializer
    implements PrimitiveSerializer<ReportCashflowGranularityEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'day': 'day',
    'week': 'week',
    'month': 'month',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'day': 'day',
    'week': 'week',
    'month': 'month',
  };

  @override
  final Iterable<Type> types = const <Type>[ReportCashflowGranularityEnum];
  @override
  final String wireName = 'ReportCashflowGranularityEnum';

  @override
  Object serialize(
          Serializers serializers, ReportCashflowGranularityEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  ReportCashflowGranularityEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      ReportCashflowGranularityEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$ReportCashflow extends ReportCashflow {
  @override
  final ReportCashflowGranularityEnum granularity;
  @override
  final BuiltList<ReportCashflowPoint> series;
  @override
  final Currency currency;
  @override
  final Date from;
  @override
  final Date to;
  @override
  final bool approximated;
  @override
  final bool foreignCurrencyExcluded;
  @override
  final int excludedJournalCount;

  factory _$ReportCashflow([void Function(ReportCashflowBuilder)? updates]) =>
      (ReportCashflowBuilder()..update(updates))._build();

  _$ReportCashflow._(
      {required this.granularity,
      required this.series,
      required this.currency,
      required this.from,
      required this.to,
      required this.approximated,
      required this.foreignCurrencyExcluded,
      required this.excludedJournalCount})
      : super._();
  @override
  ReportCashflow rebuild(void Function(ReportCashflowBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ReportCashflowBuilder toBuilder() => ReportCashflowBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ReportCashflow &&
        granularity == other.granularity &&
        series == other.series &&
        currency == other.currency &&
        from == other.from &&
        to == other.to &&
        approximated == other.approximated &&
        foreignCurrencyExcluded == other.foreignCurrencyExcluded &&
        excludedJournalCount == other.excludedJournalCount;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, granularity.hashCode);
    _$hash = $jc(_$hash, series.hashCode);
    _$hash = $jc(_$hash, currency.hashCode);
    _$hash = $jc(_$hash, from.hashCode);
    _$hash = $jc(_$hash, to.hashCode);
    _$hash = $jc(_$hash, approximated.hashCode);
    _$hash = $jc(_$hash, foreignCurrencyExcluded.hashCode);
    _$hash = $jc(_$hash, excludedJournalCount.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'ReportCashflow')
          ..add('granularity', granularity)
          ..add('series', series)
          ..add('currency', currency)
          ..add('from', from)
          ..add('to', to)
          ..add('approximated', approximated)
          ..add('foreignCurrencyExcluded', foreignCurrencyExcluded)
          ..add('excludedJournalCount', excludedJournalCount))
        .toString();
  }
}

class ReportCashflowBuilder
    implements
        Builder<ReportCashflow, ReportCashflowBuilder>,
        ReportExcludedBuilder {
  _$ReportCashflow? _$v;

  ReportCashflowGranularityEnum? _granularity;
  ReportCashflowGranularityEnum? get granularity => _$this._granularity;
  set granularity(covariant ReportCashflowGranularityEnum? granularity) =>
      _$this._granularity = granularity;

  ListBuilder<ReportCashflowPoint>? _series;
  ListBuilder<ReportCashflowPoint> get series =>
      _$this._series ??= ListBuilder<ReportCashflowPoint>();
  set series(covariant ListBuilder<ReportCashflowPoint>? series) =>
      _$this._series = series;

  Currency? _currency;
  Currency? get currency => _$this._currency;
  set currency(covariant Currency? currency) => _$this._currency = currency;

  Date? _from;
  Date? get from => _$this._from;
  set from(covariant Date? from) => _$this._from = from;

  Date? _to;
  Date? get to => _$this._to;
  set to(covariant Date? to) => _$this._to = to;

  bool? _approximated;
  bool? get approximated => _$this._approximated;
  set approximated(covariant bool? approximated) =>
      _$this._approximated = approximated;

  bool? _foreignCurrencyExcluded;
  bool? get foreignCurrencyExcluded => _$this._foreignCurrencyExcluded;
  set foreignCurrencyExcluded(covariant bool? foreignCurrencyExcluded) =>
      _$this._foreignCurrencyExcluded = foreignCurrencyExcluded;

  int? _excludedJournalCount;
  int? get excludedJournalCount => _$this._excludedJournalCount;
  set excludedJournalCount(covariant int? excludedJournalCount) =>
      _$this._excludedJournalCount = excludedJournalCount;

  ReportCashflowBuilder() {
    ReportCashflow._defaults(this);
  }

  ReportCashflowBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _granularity = $v.granularity;
      _series = $v.series.toBuilder();
      _currency = $v.currency;
      _from = $v.from;
      _to = $v.to;
      _approximated = $v.approximated;
      _foreignCurrencyExcluded = $v.foreignCurrencyExcluded;
      _excludedJournalCount = $v.excludedJournalCount;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(covariant ReportCashflow other) {
    _$v = other as _$ReportCashflow;
  }

  @override
  void update(void Function(ReportCashflowBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ReportCashflow build() => _build();

  _$ReportCashflow _build() {
    _$ReportCashflow _$result;
    try {
      _$result = _$v ??
          _$ReportCashflow._(
            granularity: BuiltValueNullFieldError.checkNotNull(
                granularity, r'ReportCashflow', 'granularity'),
            series: series.build(),
            currency: BuiltValueNullFieldError.checkNotNull(
                currency, r'ReportCashflow', 'currency'),
            from: BuiltValueNullFieldError.checkNotNull(
                from, r'ReportCashflow', 'from'),
            to: BuiltValueNullFieldError.checkNotNull(
                to, r'ReportCashflow', 'to'),
            approximated: BuiltValueNullFieldError.checkNotNull(
                approximated, r'ReportCashflow', 'approximated'),
            foreignCurrencyExcluded: BuiltValueNullFieldError.checkNotNull(
                foreignCurrencyExcluded,
                r'ReportCashflow',
                'foreignCurrencyExcluded'),
            excludedJournalCount: BuiltValueNullFieldError.checkNotNull(
                excludedJournalCount,
                r'ReportCashflow',
                'excludedJournalCount'),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'series';
        series.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'ReportCashflow', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
