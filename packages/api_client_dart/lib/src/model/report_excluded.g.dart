// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'report_excluded.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

abstract class ReportExcludedBuilder {
  void replace(ReportExcluded other);
  void update(void Function(ReportExcludedBuilder) updates);
  bool? get approximated;
  set approximated(bool? approximated);

  bool? get foreignCurrencyExcluded;
  set foreignCurrencyExcluded(bool? foreignCurrencyExcluded);

  int? get excludedJournalCount;
  set excludedJournalCount(int? excludedJournalCount);
}

class _$$ReportExcluded extends $ReportExcluded {
  @override
  final bool approximated;
  @override
  final bool foreignCurrencyExcluded;
  @override
  final int excludedJournalCount;

  factory _$$ReportExcluded([void Function($ReportExcludedBuilder)? updates]) =>
      ($ReportExcludedBuilder()..update(updates))._build();

  _$$ReportExcluded._(
      {required this.approximated,
      required this.foreignCurrencyExcluded,
      required this.excludedJournalCount})
      : super._();
  @override
  $ReportExcluded rebuild(void Function($ReportExcludedBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  $ReportExcludedBuilder toBuilder() => $ReportExcludedBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is $ReportExcluded &&
        approximated == other.approximated &&
        foreignCurrencyExcluded == other.foreignCurrencyExcluded &&
        excludedJournalCount == other.excludedJournalCount;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, approximated.hashCode);
    _$hash = $jc(_$hash, foreignCurrencyExcluded.hashCode);
    _$hash = $jc(_$hash, excludedJournalCount.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'$ReportExcluded')
          ..add('approximated', approximated)
          ..add('foreignCurrencyExcluded', foreignCurrencyExcluded)
          ..add('excludedJournalCount', excludedJournalCount))
        .toString();
  }
}

class $ReportExcludedBuilder
    implements
        Builder<$ReportExcluded, $ReportExcludedBuilder>,
        ReportExcludedBuilder {
  _$$ReportExcluded? _$v;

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

  $ReportExcludedBuilder() {
    $ReportExcluded._defaults(this);
  }

  $ReportExcludedBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _approximated = $v.approximated;
      _foreignCurrencyExcluded = $v.foreignCurrencyExcluded;
      _excludedJournalCount = $v.excludedJournalCount;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(covariant $ReportExcluded other) {
    _$v = other as _$$ReportExcluded;
  }

  @override
  void update(void Function($ReportExcludedBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  $ReportExcluded build() => _build();

  _$$ReportExcluded _build() {
    final _$result = _$v ??
        _$$ReportExcluded._(
          approximated: BuiltValueNullFieldError.checkNotNull(
              approximated, r'$ReportExcluded', 'approximated'),
          foreignCurrencyExcluded: BuiltValueNullFieldError.checkNotNull(
              foreignCurrencyExcluded,
              r'$ReportExcluded',
              'foreignCurrencyExcluded'),
          excludedJournalCount: BuiltValueNullFieldError.checkNotNull(
              excludedJournalCount, r'$ReportExcluded', 'excludedJournalCount'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
