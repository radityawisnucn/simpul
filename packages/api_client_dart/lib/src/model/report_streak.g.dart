// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'report_streak.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$ReportStreak extends ReportStreak {
  @override
  final Date today;
  @override
  final int currentDays;
  @override
  final int longestDays;
  @override
  final int totalDays;
  @override
  final BuiltList<Date> days;

  factory _$ReportStreak([void Function(ReportStreakBuilder)? updates]) =>
      (ReportStreakBuilder()..update(updates))._build();

  _$ReportStreak._(
      {required this.today,
      required this.currentDays,
      required this.longestDays,
      required this.totalDays,
      required this.days})
      : super._();
  @override
  ReportStreak rebuild(void Function(ReportStreakBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ReportStreakBuilder toBuilder() => ReportStreakBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ReportStreak &&
        today == other.today &&
        currentDays == other.currentDays &&
        longestDays == other.longestDays &&
        totalDays == other.totalDays &&
        days == other.days;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, today.hashCode);
    _$hash = $jc(_$hash, currentDays.hashCode);
    _$hash = $jc(_$hash, longestDays.hashCode);
    _$hash = $jc(_$hash, totalDays.hashCode);
    _$hash = $jc(_$hash, days.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'ReportStreak')
          ..add('today', today)
          ..add('currentDays', currentDays)
          ..add('longestDays', longestDays)
          ..add('totalDays', totalDays)
          ..add('days', days))
        .toString();
  }
}

class ReportStreakBuilder
    implements Builder<ReportStreak, ReportStreakBuilder> {
  _$ReportStreak? _$v;

  Date? _today;
  Date? get today => _$this._today;
  set today(Date? today) => _$this._today = today;

  int? _currentDays;
  int? get currentDays => _$this._currentDays;
  set currentDays(int? currentDays) => _$this._currentDays = currentDays;

  int? _longestDays;
  int? get longestDays => _$this._longestDays;
  set longestDays(int? longestDays) => _$this._longestDays = longestDays;

  int? _totalDays;
  int? get totalDays => _$this._totalDays;
  set totalDays(int? totalDays) => _$this._totalDays = totalDays;

  ListBuilder<Date>? _days;
  ListBuilder<Date> get days => _$this._days ??= ListBuilder<Date>();
  set days(ListBuilder<Date>? days) => _$this._days = days;

  ReportStreakBuilder() {
    ReportStreak._defaults(this);
  }

  ReportStreakBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _today = $v.today;
      _currentDays = $v.currentDays;
      _longestDays = $v.longestDays;
      _totalDays = $v.totalDays;
      _days = $v.days.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(ReportStreak other) {
    _$v = other as _$ReportStreak;
  }

  @override
  void update(void Function(ReportStreakBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ReportStreak build() => _build();

  _$ReportStreak _build() {
    _$ReportStreak _$result;
    try {
      _$result = _$v ??
          _$ReportStreak._(
            today: BuiltValueNullFieldError.checkNotNull(
                today, r'ReportStreak', 'today'),
            currentDays: BuiltValueNullFieldError.checkNotNull(
                currentDays, r'ReportStreak', 'currentDays'),
            longestDays: BuiltValueNullFieldError.checkNotNull(
                longestDays, r'ReportStreak', 'longestDays'),
            totalDays: BuiltValueNullFieldError.checkNotNull(
                totalDays, r'ReportStreak', 'totalDays'),
            days: days.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'days';
        days.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'ReportStreak', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
