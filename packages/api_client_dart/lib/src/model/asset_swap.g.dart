// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'asset_swap.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$AssetSwap extends AssetSwap {
  @override
  final String fromId;
  @override
  final int fromVersion;
  @override
  final String fromQuantity;
  @override
  final String toId;
  @override
  final int toVersion;
  @override
  final String toQuantity;

  factory _$AssetSwap([void Function(AssetSwapBuilder)? updates]) =>
      (AssetSwapBuilder()..update(updates))._build();

  _$AssetSwap._(
      {required this.fromId,
      required this.fromVersion,
      required this.fromQuantity,
      required this.toId,
      required this.toVersion,
      required this.toQuantity})
      : super._();
  @override
  AssetSwap rebuild(void Function(AssetSwapBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  AssetSwapBuilder toBuilder() => AssetSwapBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is AssetSwap &&
        fromId == other.fromId &&
        fromVersion == other.fromVersion &&
        fromQuantity == other.fromQuantity &&
        toId == other.toId &&
        toVersion == other.toVersion &&
        toQuantity == other.toQuantity;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, fromId.hashCode);
    _$hash = $jc(_$hash, fromVersion.hashCode);
    _$hash = $jc(_$hash, fromQuantity.hashCode);
    _$hash = $jc(_$hash, toId.hashCode);
    _$hash = $jc(_$hash, toVersion.hashCode);
    _$hash = $jc(_$hash, toQuantity.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'AssetSwap')
          ..add('fromId', fromId)
          ..add('fromVersion', fromVersion)
          ..add('fromQuantity', fromQuantity)
          ..add('toId', toId)
          ..add('toVersion', toVersion)
          ..add('toQuantity', toQuantity))
        .toString();
  }
}

class AssetSwapBuilder implements Builder<AssetSwap, AssetSwapBuilder> {
  _$AssetSwap? _$v;

  String? _fromId;
  String? get fromId => _$this._fromId;
  set fromId(String? fromId) => _$this._fromId = fromId;

  int? _fromVersion;
  int? get fromVersion => _$this._fromVersion;
  set fromVersion(int? fromVersion) => _$this._fromVersion = fromVersion;

  String? _fromQuantity;
  String? get fromQuantity => _$this._fromQuantity;
  set fromQuantity(String? fromQuantity) => _$this._fromQuantity = fromQuantity;

  String? _toId;
  String? get toId => _$this._toId;
  set toId(String? toId) => _$this._toId = toId;

  int? _toVersion;
  int? get toVersion => _$this._toVersion;
  set toVersion(int? toVersion) => _$this._toVersion = toVersion;

  String? _toQuantity;
  String? get toQuantity => _$this._toQuantity;
  set toQuantity(String? toQuantity) => _$this._toQuantity = toQuantity;

  AssetSwapBuilder() {
    AssetSwap._defaults(this);
  }

  AssetSwapBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _fromId = $v.fromId;
      _fromVersion = $v.fromVersion;
      _fromQuantity = $v.fromQuantity;
      _toId = $v.toId;
      _toVersion = $v.toVersion;
      _toQuantity = $v.toQuantity;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(AssetSwap other) {
    _$v = other as _$AssetSwap;
  }

  @override
  void update(void Function(AssetSwapBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  AssetSwap build() => _build();

  _$AssetSwap _build() {
    final _$result = _$v ??
        _$AssetSwap._(
          fromId: BuiltValueNullFieldError.checkNotNull(
              fromId, r'AssetSwap', 'fromId'),
          fromVersion: BuiltValueNullFieldError.checkNotNull(
              fromVersion, r'AssetSwap', 'fromVersion'),
          fromQuantity: BuiltValueNullFieldError.checkNotNull(
              fromQuantity, r'AssetSwap', 'fromQuantity'),
          toId:
              BuiltValueNullFieldError.checkNotNull(toId, r'AssetSwap', 'toId'),
          toVersion: BuiltValueNullFieldError.checkNotNull(
              toVersion, r'AssetSwap', 'toVersion'),
          toQuantity: BuiltValueNullFieldError.checkNotNull(
              toQuantity, r'AssetSwap', 'toQuantity'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
