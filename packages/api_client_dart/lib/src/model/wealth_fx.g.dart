// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'wealth_fx.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$WealthFx extends WealthFx {
  @override
  final String rate;
  @override
  final Date rateDate;
  @override
  final DateTime rateFetchedAt;
  @override
  final bool stale;

  factory _$WealthFx([void Function(WealthFxBuilder)? updates]) =>
      (WealthFxBuilder()..update(updates))._build();

  _$WealthFx._(
      {required this.rate,
      required this.rateDate,
      required this.rateFetchedAt,
      required this.stale})
      : super._();
  @override
  WealthFx rebuild(void Function(WealthFxBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  WealthFxBuilder toBuilder() => WealthFxBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is WealthFx &&
        rate == other.rate &&
        rateDate == other.rateDate &&
        rateFetchedAt == other.rateFetchedAt &&
        stale == other.stale;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, rate.hashCode);
    _$hash = $jc(_$hash, rateDate.hashCode);
    _$hash = $jc(_$hash, rateFetchedAt.hashCode);
    _$hash = $jc(_$hash, stale.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'WealthFx')
          ..add('rate', rate)
          ..add('rateDate', rateDate)
          ..add('rateFetchedAt', rateFetchedAt)
          ..add('stale', stale))
        .toString();
  }
}

class WealthFxBuilder implements Builder<WealthFx, WealthFxBuilder> {
  _$WealthFx? _$v;

  String? _rate;
  String? get rate => _$this._rate;
  set rate(String? rate) => _$this._rate = rate;

  Date? _rateDate;
  Date? get rateDate => _$this._rateDate;
  set rateDate(Date? rateDate) => _$this._rateDate = rateDate;

  DateTime? _rateFetchedAt;
  DateTime? get rateFetchedAt => _$this._rateFetchedAt;
  set rateFetchedAt(DateTime? rateFetchedAt) =>
      _$this._rateFetchedAt = rateFetchedAt;

  bool? _stale;
  bool? get stale => _$this._stale;
  set stale(bool? stale) => _$this._stale = stale;

  WealthFxBuilder() {
    WealthFx._defaults(this);
  }

  WealthFxBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _rate = $v.rate;
      _rateDate = $v.rateDate;
      _rateFetchedAt = $v.rateFetchedAt;
      _stale = $v.stale;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(WealthFx other) {
    _$v = other as _$WealthFx;
  }

  @override
  void update(void Function(WealthFxBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  WealthFx build() => _build();

  _$WealthFx _build() {
    final _$result = _$v ??
        _$WealthFx._(
          rate:
              BuiltValueNullFieldError.checkNotNull(rate, r'WealthFx', 'rate'),
          rateDate: BuiltValueNullFieldError.checkNotNull(
              rateDate, r'WealthFx', 'rateDate'),
          rateFetchedAt: BuiltValueNullFieldError.checkNotNull(
              rateFetchedAt, r'WealthFx', 'rateFetchedAt'),
          stale: BuiltValueNullFieldError.checkNotNull(
              stale, r'WealthFx', 'stale'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
