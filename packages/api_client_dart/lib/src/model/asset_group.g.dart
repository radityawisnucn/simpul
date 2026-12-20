// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'asset_group.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$AssetGroup extends AssetGroup {
  @override
  final AssetClass assetClass;
  @override
  final BuiltList<Asset> assets;

  factory _$AssetGroup([void Function(AssetGroupBuilder)? updates]) =>
      (AssetGroupBuilder()..update(updates))._build();

  _$AssetGroup._({required this.assetClass, required this.assets}) : super._();
  @override
  AssetGroup rebuild(void Function(AssetGroupBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  AssetGroupBuilder toBuilder() => AssetGroupBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is AssetGroup &&
        assetClass == other.assetClass &&
        assets == other.assets;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, assetClass.hashCode);
    _$hash = $jc(_$hash, assets.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'AssetGroup')
          ..add('assetClass', assetClass)
          ..add('assets', assets))
        .toString();
  }
}

class AssetGroupBuilder implements Builder<AssetGroup, AssetGroupBuilder> {
  _$AssetGroup? _$v;

  AssetClass? _assetClass;
  AssetClass? get assetClass => _$this._assetClass;
  set assetClass(AssetClass? assetClass) => _$this._assetClass = assetClass;

  ListBuilder<Asset>? _assets;
  ListBuilder<Asset> get assets => _$this._assets ??= ListBuilder<Asset>();
  set assets(ListBuilder<Asset>? assets) => _$this._assets = assets;

  AssetGroupBuilder() {
    AssetGroup._defaults(this);
  }

  AssetGroupBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _assetClass = $v.assetClass;
      _assets = $v.assets.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(AssetGroup other) {
    _$v = other as _$AssetGroup;
  }

  @override
  void update(void Function(AssetGroupBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  AssetGroup build() => _build();

  _$AssetGroup _build() {
    _$AssetGroup _$result;
    try {
      _$result = _$v ??
          _$AssetGroup._(
            assetClass: BuiltValueNullFieldError.checkNotNull(
                assetClass, r'AssetGroup', 'assetClass'),
            assets: assets.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'assets';
        assets.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'AssetGroup', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
