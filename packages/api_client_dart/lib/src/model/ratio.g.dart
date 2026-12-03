// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'ratio.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$Ratio extends Ratio {
  @override
  final int needs;
  @override
  final int wants;
  @override
  final int savings;

  factory _$Ratio([void Function(RatioBuilder)? updates]) =>
      (RatioBuilder()..update(updates))._build();

  _$Ratio._({required this.needs, required this.wants, required this.savings})
      : super._();
  @override
  Ratio rebuild(void Function(RatioBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  RatioBuilder toBuilder() => RatioBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is Ratio &&
        needs == other.needs &&
        wants == other.wants &&
        savings == other.savings;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, needs.hashCode);
    _$hash = $jc(_$hash, wants.hashCode);
    _$hash = $jc(_$hash, savings.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'Ratio')
          ..add('needs', needs)
          ..add('wants', wants)
          ..add('savings', savings))
        .toString();
  }
}

class RatioBuilder implements Builder<Ratio, RatioBuilder> {
  _$Ratio? _$v;

  int? _needs;
  int? get needs => _$this._needs;
  set needs(int? needs) => _$this._needs = needs;

  int? _wants;
  int? get wants => _$this._wants;
  set wants(int? wants) => _$this._wants = wants;

  int? _savings;
  int? get savings => _$this._savings;
  set savings(int? savings) => _$this._savings = savings;

  RatioBuilder() {
    Ratio._defaults(this);
  }

  RatioBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _needs = $v.needs;
      _wants = $v.wants;
      _savings = $v.savings;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(Ratio other) {
    _$v = other as _$Ratio;
  }

  @override
  void update(void Function(RatioBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  Ratio build() => _build();

  _$Ratio _build() {
    final _$result = _$v ??
        _$Ratio._(
          needs:
              BuiltValueNullFieldError.checkNotNull(needs, r'Ratio', 'needs'),
          wants:
              BuiltValueNullFieldError.checkNotNull(wants, r'Ratio', 'wants'),
          savings: BuiltValueNullFieldError.checkNotNull(
              savings, r'Ratio', 'savings'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
