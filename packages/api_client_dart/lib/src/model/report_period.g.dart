// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'report_period.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$ReportPeriod extends ReportPeriod {
  @override
  final Date start;
  @override
  final Date end;

  factory _$ReportPeriod([void Function(ReportPeriodBuilder)? updates]) =>
      (ReportPeriodBuilder()..update(updates))._build();

  _$ReportPeriod._({required this.start, required this.end}) : super._();
  @override
  ReportPeriod rebuild(void Function(ReportPeriodBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ReportPeriodBuilder toBuilder() => ReportPeriodBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ReportPeriod && start == other.start && end == other.end;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, start.hashCode);
    _$hash = $jc(_$hash, end.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'ReportPeriod')
          ..add('start', start)
          ..add('end', end))
        .toString();
  }
}

class ReportPeriodBuilder
    implements Builder<ReportPeriod, ReportPeriodBuilder> {
  _$ReportPeriod? _$v;

  Date? _start;
  Date? get start => _$this._start;
  set start(Date? start) => _$this._start = start;

  Date? _end;
  Date? get end => _$this._end;
  set end(Date? end) => _$this._end = end;

  ReportPeriodBuilder() {
    ReportPeriod._defaults(this);
  }

  ReportPeriodBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _start = $v.start;
      _end = $v.end;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(ReportPeriod other) {
    _$v = other as _$ReportPeriod;
  }

  @override
  void update(void Function(ReportPeriodBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ReportPeriod build() => _build();

  _$ReportPeriod _build() {
    final _$result = _$v ??
        _$ReportPeriod._(
          start: BuiltValueNullFieldError.checkNotNull(
              start, r'ReportPeriod', 'start'),
          end: BuiltValueNullFieldError.checkNotNull(
              end, r'ReportPeriod', 'end'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
