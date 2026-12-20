// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'report_ratio.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$ReportRatio extends ReportRatio {
  @override
  final ReportPeriod period;
  @override
  final Currency currency;
  @override
  final BuiltList<ReportRatioKind> kinds;
  @override
  final int unassignedMinor;
  @override
  final bool approximated;
  @override
  final bool foreignCurrencyExcluded;
  @override
  final int excludedJournalCount;

  factory _$ReportRatio([void Function(ReportRatioBuilder)? updates]) =>
      (ReportRatioBuilder()..update(updates))._build();

  _$ReportRatio._(
      {required this.period,
      required this.currency,
      required this.kinds,
      required this.unassignedMinor,
      required this.approximated,
      required this.foreignCurrencyExcluded,
      required this.excludedJournalCount})
      : super._();
  @override
  ReportRatio rebuild(void Function(ReportRatioBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ReportRatioBuilder toBuilder() => ReportRatioBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ReportRatio &&
        period == other.period &&
        currency == other.currency &&
        kinds == other.kinds &&
        unassignedMinor == other.unassignedMinor &&
        approximated == other.approximated &&
        foreignCurrencyExcluded == other.foreignCurrencyExcluded &&
        excludedJournalCount == other.excludedJournalCount;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, period.hashCode);
    _$hash = $jc(_$hash, currency.hashCode);
    _$hash = $jc(_$hash, kinds.hashCode);
    _$hash = $jc(_$hash, unassignedMinor.hashCode);
    _$hash = $jc(_$hash, approximated.hashCode);
    _$hash = $jc(_$hash, foreignCurrencyExcluded.hashCode);
    _$hash = $jc(_$hash, excludedJournalCount.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'ReportRatio')
          ..add('period', period)
          ..add('currency', currency)
          ..add('kinds', kinds)
          ..add('unassignedMinor', unassignedMinor)
          ..add('approximated', approximated)
          ..add('foreignCurrencyExcluded', foreignCurrencyExcluded)
          ..add('excludedJournalCount', excludedJournalCount))
        .toString();
  }
}

class ReportRatioBuilder
    implements Builder<ReportRatio, ReportRatioBuilder>, ReportExcludedBuilder {
  _$ReportRatio? _$v;

  ReportPeriodBuilder? _period;
  ReportPeriodBuilder get period => _$this._period ??= ReportPeriodBuilder();
  set period(covariant ReportPeriodBuilder? period) => _$this._period = period;

  Currency? _currency;
  Currency? get currency => _$this._currency;
  set currency(covariant Currency? currency) => _$this._currency = currency;

  ListBuilder<ReportRatioKind>? _kinds;
  ListBuilder<ReportRatioKind> get kinds =>
      _$this._kinds ??= ListBuilder<ReportRatioKind>();
  set kinds(covariant ListBuilder<ReportRatioKind>? kinds) =>
      _$this._kinds = kinds;

  int? _unassignedMinor;
  int? get unassignedMinor => _$this._unassignedMinor;
  set unassignedMinor(covariant int? unassignedMinor) =>
      _$this._unassignedMinor = unassignedMinor;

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

  ReportRatioBuilder() {
    ReportRatio._defaults(this);
  }

  ReportRatioBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _period = $v.period.toBuilder();
      _currency = $v.currency;
      _kinds = $v.kinds.toBuilder();
      _unassignedMinor = $v.unassignedMinor;
      _approximated = $v.approximated;
      _foreignCurrencyExcluded = $v.foreignCurrencyExcluded;
      _excludedJournalCount = $v.excludedJournalCount;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(covariant ReportRatio other) {
    _$v = other as _$ReportRatio;
  }

  @override
  void update(void Function(ReportRatioBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ReportRatio build() => _build();

  _$ReportRatio _build() {
    _$ReportRatio _$result;
    try {
      _$result = _$v ??
          _$ReportRatio._(
            period: period.build(),
            currency: BuiltValueNullFieldError.checkNotNull(
                currency, r'ReportRatio', 'currency'),
            kinds: kinds.build(),
            unassignedMinor: BuiltValueNullFieldError.checkNotNull(
                unassignedMinor, r'ReportRatio', 'unassignedMinor'),
            approximated: BuiltValueNullFieldError.checkNotNull(
                approximated, r'ReportRatio', 'approximated'),
            foreignCurrencyExcluded: BuiltValueNullFieldError.checkNotNull(
                foreignCurrencyExcluded,
                r'ReportRatio',
                'foreignCurrencyExcluded'),
            excludedJournalCount: BuiltValueNullFieldError.checkNotNull(
                excludedJournalCount, r'ReportRatio', 'excludedJournalCount'),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'period';
        period.build();

        _$failedField = 'kinds';
        kinds.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'ReportRatio', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
