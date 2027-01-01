// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'space_list.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$SpaceList extends SpaceList {
  @override
  final BuiltList<Space> items;

  factory _$SpaceList([void Function(SpaceListBuilder)? updates]) =>
      (SpaceListBuilder()..update(updates))._build();

  _$SpaceList._({required this.items}) : super._();
  @override
  SpaceList rebuild(void Function(SpaceListBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  SpaceListBuilder toBuilder() => SpaceListBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is SpaceList && items == other.items;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, items.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'SpaceList')..add('items', items))
        .toString();
  }
}

class SpaceListBuilder implements Builder<SpaceList, SpaceListBuilder> {
  _$SpaceList? _$v;

  ListBuilder<Space>? _items;
  ListBuilder<Space> get items => _$this._items ??= ListBuilder<Space>();
  set items(ListBuilder<Space>? items) => _$this._items = items;

  SpaceListBuilder() {
    SpaceList._defaults(this);
  }

  SpaceListBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _items = $v.items.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(SpaceList other) {
    _$v = other as _$SpaceList;
  }

  @override
  void update(void Function(SpaceListBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  SpaceList build() => _build();

  _$SpaceList _build() {
    _$SpaceList _$result;
    try {
      _$result = _$v ??
          _$SpaceList._(
            items: items.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'items';
        items.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'SpaceList', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
