// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'asset_swap_result.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$AssetSwapResult extends AssetSwapResult {
  @override
  final Asset from;
  @override
  final Asset to;

  factory _$AssetSwapResult([void Function(AssetSwapResultBuilder)? updates]) =>
      (AssetSwapResultBuilder()..update(updates))._build();

  _$AssetSwapResult._({required this.from, required this.to}) : super._();
  @override
  AssetSwapResult rebuild(void Function(AssetSwapResultBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  AssetSwapResultBuilder toBuilder() => AssetSwapResultBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is AssetSwapResult && from == other.from && to == other.to;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, from.hashCode);
    _$hash = $jc(_$hash, to.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'AssetSwapResult')
          ..add('from', from)
          ..add('to', to))
        .toString();
  }
}

class AssetSwapResultBuilder
    implements Builder<AssetSwapResult, AssetSwapResultBuilder> {
  _$AssetSwapResult? _$v;

  AssetBuilder? _from;
  AssetBuilder get from => _$this._from ??= AssetBuilder();
  set from(AssetBuilder? from) => _$this._from = from;

  AssetBuilder? _to;
  AssetBuilder get to => _$this._to ??= AssetBuilder();
  set to(AssetBuilder? to) => _$this._to = to;

  AssetSwapResultBuilder() {
    AssetSwapResult._defaults(this);
  }

  AssetSwapResultBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _from = $v.from.toBuilder();
      _to = $v.to.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(AssetSwapResult other) {
    _$v = other as _$AssetSwapResult;
  }

  @override
  void update(void Function(AssetSwapResultBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  AssetSwapResult build() => _build();

  _$AssetSwapResult _build() {
    _$AssetSwapResult _$result;
    try {
      _$result = _$v ??
          _$AssetSwapResult._(
            from: from.build(),
            to: to.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'from';
        from.build();
        _$failedField = 'to';
        to.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'AssetSwapResult', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
