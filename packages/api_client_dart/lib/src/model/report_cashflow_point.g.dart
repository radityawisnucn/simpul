// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'report_cashflow_point.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$ReportCashflowPoint extends ReportCashflowPoint {
  @override
  final Date start;
  @override
  final int inflowMinor;
  @override
  final int outflowMinor;
  @override
  final int netMinor;

  factory _$ReportCashflowPoint(
          [void Function(ReportCashflowPointBuilder)? updates]) =>
      (ReportCashflowPointBuilder()..update(updates))._build();

  _$ReportCashflowPoint._(
      {required this.start,
      required this.inflowMinor,
      required this.outflowMinor,
      required this.netMinor})
      : super._();
  @override
  ReportCashflowPoint rebuild(
          void Function(ReportCashflowPointBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ReportCashflowPointBuilder toBuilder() =>
      ReportCashflowPointBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ReportCashflowPoint &&
        start == other.start &&
        inflowMinor == other.inflowMinor &&
        outflowMinor == other.outflowMinor &&
        netMinor == other.netMinor;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, start.hashCode);
    _$hash = $jc(_$hash, inflowMinor.hashCode);
    _$hash = $jc(_$hash, outflowMinor.hashCode);
    _$hash = $jc(_$hash, netMinor.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'ReportCashflowPoint')
          ..add('start', start)
          ..add('inflowMinor', inflowMinor)
          ..add('outflowMinor', outflowMinor)
          ..add('netMinor', netMinor))
        .toString();
  }
}

class ReportCashflowPointBuilder
    implements Builder<ReportCashflowPoint, ReportCashflowPointBuilder> {
  _$ReportCashflowPoint? _$v;

  Date? _start;
  Date? get start => _$this._start;
  set start(Date? start) => _$this._start = start;

  int? _inflowMinor;
  int? get inflowMinor => _$this._inflowMinor;
  set inflowMinor(int? inflowMinor) => _$this._inflowMinor = inflowMinor;

  int? _outflowMinor;
  int? get outflowMinor => _$this._outflowMinor;
  set outflowMinor(int? outflowMinor) => _$this._outflowMinor = outflowMinor;

  int? _netMinor;
  int? get netMinor => _$this._netMinor;
  set netMinor(int? netMinor) => _$this._netMinor = netMinor;

  ReportCashflowPointBuilder() {
    ReportCashflowPoint._defaults(this);
  }

  ReportCashflowPointBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _start = $v.start;
      _inflowMinor = $v.inflowMinor;
      _outflowMinor = $v.outflowMinor;
      _netMinor = $v.netMinor;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(ReportCashflowPoint other) {
    _$v = other as _$ReportCashflowPoint;
  }

  @override
  void update(void Function(ReportCashflowPointBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ReportCashflowPoint build() => _build();

  _$ReportCashflowPoint _build() {
    final _$result = _$v ??
        _$ReportCashflowPoint._(
          start: BuiltValueNullFieldError.checkNotNull(
              start, r'ReportCashflowPoint', 'start'),
          inflowMinor: BuiltValueNullFieldError.checkNotNull(
              inflowMinor, r'ReportCashflowPoint', 'inflowMinor'),
          outflowMinor: BuiltValueNullFieldError.checkNotNull(
              outflowMinor, r'ReportCashflowPoint', 'outflowMinor'),
          netMinor: BuiltValueNullFieldError.checkNotNull(
              netMinor, r'ReportCashflowPoint', 'netMinor'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
