// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'asset_list.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$AssetList extends AssetList {
  @override
  final BuiltList<AssetGroup> groups;

  factory _$AssetList([void Function(AssetListBuilder)? updates]) =>
      (AssetListBuilder()..update(updates))._build();

  _$AssetList._({required this.groups}) : super._();
  @override
  AssetList rebuild(void Function(AssetListBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  AssetListBuilder toBuilder() => AssetListBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is AssetList && groups == other.groups;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, groups.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'AssetList')..add('groups', groups))
        .toString();
  }
}

class AssetListBuilder implements Builder<AssetList, AssetListBuilder> {
  _$AssetList? _$v;

  ListBuilder<AssetGroup>? _groups;
  ListBuilder<AssetGroup> get groups =>
      _$this._groups ??= ListBuilder<AssetGroup>();
  set groups(ListBuilder<AssetGroup>? groups) => _$this._groups = groups;

  AssetListBuilder() {
    AssetList._defaults(this);
  }

  AssetListBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _groups = $v.groups.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(AssetList other) {
    _$v = other as _$AssetList;
  }

  @override
  void update(void Function(AssetListBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  AssetList build() => _build();

  _$AssetList _build() {
    _$AssetList _$result;
    try {
      _$result = _$v ??
          _$AssetList._(
            groups: groups.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'groups';
        groups.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'AssetList', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
