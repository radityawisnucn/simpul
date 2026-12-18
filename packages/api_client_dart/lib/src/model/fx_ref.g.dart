// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'fx_ref.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$FxRef extends FxRef {
  @override
  final String rate;
  @override
  final Date rateDate;
  @override
  final bool stale;

  factory _$FxRef([void Function(FxRefBuilder)? updates]) =>
      (FxRefBuilder()..update(updates))._build();

  _$FxRef._({required this.rate, required this.rateDate, required this.stale})
      : super._();
  @override
  FxRef rebuild(void Function(FxRefBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  FxRefBuilder toBuilder() => FxRefBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is FxRef &&
        rate == other.rate &&
        rateDate == other.rateDate &&
        stale == other.stale;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, rate.hashCode);
    _$hash = $jc(_$hash, rateDate.hashCode);
    _$hash = $jc(_$hash, stale.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'FxRef')
          ..add('rate', rate)
          ..add('rateDate', rateDate)
          ..add('stale', stale))
        .toString();
  }
}

class FxRefBuilder implements Builder<FxRef, FxRefBuilder> {
  _$FxRef? _$v;

  String? _rate;
  String? get rate => _$this._rate;
  set rate(String? rate) => _$this._rate = rate;

  Date? _rateDate;
  Date? get rateDate => _$this._rateDate;
  set rateDate(Date? rateDate) => _$this._rateDate = rateDate;

  bool? _stale;
  bool? get stale => _$this._stale;
  set stale(bool? stale) => _$this._stale = stale;

  FxRefBuilder() {
    FxRef._defaults(this);
  }

  FxRefBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _rate = $v.rate;
      _rateDate = $v.rateDate;
      _stale = $v.stale;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(FxRef other) {
    _$v = other as _$FxRef;
  }

  @override
  void update(void Function(FxRefBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  FxRef build() => _build();

  _$FxRef _build() {
    final _$result = _$v ??
        _$FxRef._(
          rate: BuiltValueNullFieldError.checkNotNull(rate, r'FxRef', 'rate'),
          rateDate: BuiltValueNullFieldError.checkNotNull(
              rateDate, r'FxRef', 'rateDate'),
          stale:
              BuiltValueNullFieldError.checkNotNull(stale, r'FxRef', 'stale'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
