// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'wealth_allocation.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$WealthAllocation extends WealthAllocation {
  @override
  final AssetClass assetClass;
  @override
  final Money value;
  @override
  final String sharePct;

  factory _$WealthAllocation(
          [void Function(WealthAllocationBuilder)? updates]) =>
      (WealthAllocationBuilder()..update(updates))._build();

  _$WealthAllocation._(
      {required this.assetClass, required this.value, required this.sharePct})
      : super._();
  @override
  WealthAllocation rebuild(void Function(WealthAllocationBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  WealthAllocationBuilder toBuilder() =>
      WealthAllocationBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is WealthAllocation &&
        assetClass == other.assetClass &&
        value == other.value &&
        sharePct == other.sharePct;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, assetClass.hashCode);
    _$hash = $jc(_$hash, value.hashCode);
    _$hash = $jc(_$hash, sharePct.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'WealthAllocation')
          ..add('assetClass', assetClass)
          ..add('value', value)
          ..add('sharePct', sharePct))
        .toString();
  }
}

class WealthAllocationBuilder
    implements Builder<WealthAllocation, WealthAllocationBuilder> {
  _$WealthAllocation? _$v;

  AssetClass? _assetClass;
  AssetClass? get assetClass => _$this._assetClass;
  set assetClass(AssetClass? assetClass) => _$this._assetClass = assetClass;

  MoneyBuilder? _value;
  MoneyBuilder get value => _$this._value ??= MoneyBuilder();
  set value(MoneyBuilder? value) => _$this._value = value;

  String? _sharePct;
  String? get sharePct => _$this._sharePct;
  set sharePct(String? sharePct) => _$this._sharePct = sharePct;

  WealthAllocationBuilder() {
    WealthAllocation._defaults(this);
  }

  WealthAllocationBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _assetClass = $v.assetClass;
      _value = $v.value.toBuilder();
      _sharePct = $v.sharePct;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(WealthAllocation other) {
    _$v = other as _$WealthAllocation;
  }

  @override
  void update(void Function(WealthAllocationBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  WealthAllocation build() => _build();

  _$WealthAllocation _build() {
    _$WealthAllocation _$result;
    try {
      _$result = _$v ??
          _$WealthAllocation._(
            assetClass: BuiltValueNullFieldError.checkNotNull(
                assetClass, r'WealthAllocation', 'assetClass'),
            value: value.build(),
            sharePct: BuiltValueNullFieldError.checkNotNull(
                sharePct, r'WealthAllocation', 'sharePct'),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'value';
        value.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'WealthAllocation', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
