// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'allocation_shortfalls.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$AllocationShortfalls extends AllocationShortfalls {
  @override
  final BuiltList<AllocationShortfall> items;

  factory _$AllocationShortfalls(
          [void Function(AllocationShortfallsBuilder)? updates]) =>
      (AllocationShortfallsBuilder()..update(updates))._build();

  _$AllocationShortfalls._({required this.items}) : super._();
  @override
  AllocationShortfalls rebuild(
          void Function(AllocationShortfallsBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  AllocationShortfallsBuilder toBuilder() =>
      AllocationShortfallsBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is AllocationShortfalls && items == other.items;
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
    return (newBuiltValueToStringHelper(r'AllocationShortfalls')
          ..add('items', items))
        .toString();
  }
}

class AllocationShortfallsBuilder
    implements Builder<AllocationShortfalls, AllocationShortfallsBuilder> {
  _$AllocationShortfalls? _$v;

  ListBuilder<AllocationShortfall>? _items;
  ListBuilder<AllocationShortfall> get items =>
      _$this._items ??= ListBuilder<AllocationShortfall>();
  set items(ListBuilder<AllocationShortfall>? items) => _$this._items = items;

  AllocationShortfallsBuilder() {
    AllocationShortfalls._defaults(this);
  }

  AllocationShortfallsBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _items = $v.items.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(AllocationShortfalls other) {
    _$v = other as _$AllocationShortfalls;
  }

  @override
  void update(void Function(AllocationShortfallsBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  AllocationShortfalls build() => _build();

  _$AllocationShortfalls _build() {
    _$AllocationShortfalls _$result;
    try {
      _$result = _$v ??
          _$AllocationShortfalls._(
            items: items.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'items';
        items.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'AllocationShortfalls', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
