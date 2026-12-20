// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'report_summary.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$ReportSummary extends ReportSummary {
  @override
  final int netWorthMinor;
  @override
  final ReportPeriod period;
  @override
  final int periodOutflowMinor;
  @override
  final Currency currency;
  @override
  final int periodInflowMinor;
  @override
  final int freeFundsTotalMinor;
  @override
  final bool approximated;
  @override
  final bool foreignCurrencyExcluded;
  @override
  final int excludedJournalCount;

  factory _$ReportSummary([void Function(ReportSummaryBuilder)? updates]) =>
      (ReportSummaryBuilder()..update(updates))._build();

  _$ReportSummary._(
      {required this.netWorthMinor,
      required this.period,
      required this.periodOutflowMinor,
      required this.currency,
      required this.periodInflowMinor,
      required this.freeFundsTotalMinor,
      required this.approximated,
      required this.foreignCurrencyExcluded,
      required this.excludedJournalCount})
      : super._();
  @override
  ReportSummary rebuild(void Function(ReportSummaryBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ReportSummaryBuilder toBuilder() => ReportSummaryBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ReportSummary &&
        netWorthMinor == other.netWorthMinor &&
        period == other.period &&
        periodOutflowMinor == other.periodOutflowMinor &&
        currency == other.currency &&
        periodInflowMinor == other.periodInflowMinor &&
        freeFundsTotalMinor == other.freeFundsTotalMinor &&
        approximated == other.approximated &&
        foreignCurrencyExcluded == other.foreignCurrencyExcluded &&
        excludedJournalCount == other.excludedJournalCount;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, netWorthMinor.hashCode);
    _$hash = $jc(_$hash, period.hashCode);
    _$hash = $jc(_$hash, periodOutflowMinor.hashCode);
    _$hash = $jc(_$hash, currency.hashCode);
    _$hash = $jc(_$hash, periodInflowMinor.hashCode);
    _$hash = $jc(_$hash, freeFundsTotalMinor.hashCode);
    _$hash = $jc(_$hash, approximated.hashCode);
    _$hash = $jc(_$hash, foreignCurrencyExcluded.hashCode);
    _$hash = $jc(_$hash, excludedJournalCount.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'ReportSummary')
          ..add('netWorthMinor', netWorthMinor)
          ..add('period', period)
          ..add('periodOutflowMinor', periodOutflowMinor)
          ..add('currency', currency)
          ..add('periodInflowMinor', periodInflowMinor)
          ..add('freeFundsTotalMinor', freeFundsTotalMinor)
          ..add('approximated', approximated)
          ..add('foreignCurrencyExcluded', foreignCurrencyExcluded)
          ..add('excludedJournalCount', excludedJournalCount))
        .toString();
  }
}

class ReportSummaryBuilder
    implements
        Builder<ReportSummary, ReportSummaryBuilder>,
        ReportExcludedBuilder {
  _$ReportSummary? _$v;

  int? _netWorthMinor;
  int? get netWorthMinor => _$this._netWorthMinor;
  set netWorthMinor(covariant int? netWorthMinor) =>
      _$this._netWorthMinor = netWorthMinor;

  ReportPeriodBuilder? _period;
  ReportPeriodBuilder get period => _$this._period ??= ReportPeriodBuilder();
  set period(covariant ReportPeriodBuilder? period) => _$this._period = period;

  int? _periodOutflowMinor;
  int? get periodOutflowMinor => _$this._periodOutflowMinor;
  set periodOutflowMinor(covariant int? periodOutflowMinor) =>
      _$this._periodOutflowMinor = periodOutflowMinor;

  Currency? _currency;
  Currency? get currency => _$this._currency;
  set currency(covariant Currency? currency) => _$this._currency = currency;

  int? _periodInflowMinor;
  int? get periodInflowMinor => _$this._periodInflowMinor;
  set periodInflowMinor(covariant int? periodInflowMinor) =>
      _$this._periodInflowMinor = periodInflowMinor;

  int? _freeFundsTotalMinor;
  int? get freeFundsTotalMinor => _$this._freeFundsTotalMinor;
  set freeFundsTotalMinor(covariant int? freeFundsTotalMinor) =>
      _$this._freeFundsTotalMinor = freeFundsTotalMinor;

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

  ReportSummaryBuilder() {
    ReportSummary._defaults(this);
  }

  ReportSummaryBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _netWorthMinor = $v.netWorthMinor;
      _period = $v.period.toBuilder();
      _periodOutflowMinor = $v.periodOutflowMinor;
      _currency = $v.currency;
      _periodInflowMinor = $v.periodInflowMinor;
      _freeFundsTotalMinor = $v.freeFundsTotalMinor;
      _approximated = $v.approximated;
      _foreignCurrencyExcluded = $v.foreignCurrencyExcluded;
      _excludedJournalCount = $v.excludedJournalCount;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(covariant ReportSummary other) {
    _$v = other as _$ReportSummary;
  }

  @override
  void update(void Function(ReportSummaryBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ReportSummary build() => _build();

  _$ReportSummary _build() {
    _$ReportSummary _$result;
    try {
      _$result = _$v ??
          _$ReportSummary._(
            netWorthMinor: BuiltValueNullFieldError.checkNotNull(
                netWorthMinor, r'ReportSummary', 'netWorthMinor'),
            period: period.build(),
            periodOutflowMinor: BuiltValueNullFieldError.checkNotNull(
                periodOutflowMinor, r'ReportSummary', 'periodOutflowMinor'),
            currency: BuiltValueNullFieldError.checkNotNull(
                currency, r'ReportSummary', 'currency'),
            periodInflowMinor: BuiltValueNullFieldError.checkNotNull(
                periodInflowMinor, r'ReportSummary', 'periodInflowMinor'),
            freeFundsTotalMinor: BuiltValueNullFieldError.checkNotNull(
                freeFundsTotalMinor, r'ReportSummary', 'freeFundsTotalMinor'),
            approximated: BuiltValueNullFieldError.checkNotNull(
                approximated, r'ReportSummary', 'approximated'),
            foreignCurrencyExcluded: BuiltValueNullFieldError.checkNotNull(
                foreignCurrencyExcluded,
                r'ReportSummary',
                'foreignCurrencyExcluded'),
            excludedJournalCount: BuiltValueNullFieldError.checkNotNull(
                excludedJournalCount, r'ReportSummary', 'excludedJournalCount'),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'period';
        period.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'ReportSummary', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
