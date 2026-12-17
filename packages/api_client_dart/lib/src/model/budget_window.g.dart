// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'budget_window.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$BudgetWindow extends BudgetWindow {
  @override
  final BudgetPeriod period;
  @override
  final Date start;
  @override
  final Date end;

  factory _$BudgetWindow([void Function(BudgetWindowBuilder)? updates]) =>
      (BudgetWindowBuilder()..update(updates))._build();

  _$BudgetWindow._(
      {required this.period, required this.start, required this.end})
      : super._();
  @override
  BudgetWindow rebuild(void Function(BudgetWindowBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  BudgetWindowBuilder toBuilder() => BudgetWindowBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is BudgetWindow &&
        period == other.period &&
        start == other.start &&
        end == other.end;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, period.hashCode);
    _$hash = $jc(_$hash, start.hashCode);
    _$hash = $jc(_$hash, end.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'BudgetWindow')
          ..add('period', period)
          ..add('start', start)
          ..add('end', end))
        .toString();
  }
}

class BudgetWindowBuilder
    implements Builder<BudgetWindow, BudgetWindowBuilder> {
  _$BudgetWindow? _$v;

  BudgetPeriod? _period;
  BudgetPeriod? get period => _$this._period;
  set period(BudgetPeriod? period) => _$this._period = period;

  Date? _start;
  Date? get start => _$this._start;
  set start(Date? start) => _$this._start = start;

  Date? _end;
  Date? get end => _$this._end;
  set end(Date? end) => _$this._end = end;

  BudgetWindowBuilder() {
    BudgetWindow._defaults(this);
  }

  BudgetWindowBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _period = $v.period;
      _start = $v.start;
      _end = $v.end;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(BudgetWindow other) {
    _$v = other as _$BudgetWindow;
  }

  @override
  void update(void Function(BudgetWindowBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  BudgetWindow build() => _build();

  _$BudgetWindow _build() {
    final _$result = _$v ??
        _$BudgetWindow._(
          period: BuiltValueNullFieldError.checkNotNull(
              period, r'BudgetWindow', 'period'),
          start: BuiltValueNullFieldError.checkNotNull(
              start, r'BudgetWindow', 'start'),
          end: BuiltValueNullFieldError.checkNotNull(
              end, r'BudgetWindow', 'end'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
