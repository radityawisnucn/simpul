// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'journal_list.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$JournalList extends JournalList {
  @override
  final BuiltList<JournalListItem> items;
  @override
  final String? nextCursor;

  factory _$JournalList([void Function(JournalListBuilder)? updates]) =>
      (JournalListBuilder()..update(updates))._build();

  _$JournalList._({required this.items, this.nextCursor}) : super._();
  @override
  JournalList rebuild(void Function(JournalListBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  JournalListBuilder toBuilder() => JournalListBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is JournalList &&
        items == other.items &&
        nextCursor == other.nextCursor;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, items.hashCode);
    _$hash = $jc(_$hash, nextCursor.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'JournalList')
          ..add('items', items)
          ..add('nextCursor', nextCursor))
        .toString();
  }
}

class JournalListBuilder implements Builder<JournalList, JournalListBuilder> {
  _$JournalList? _$v;

  ListBuilder<JournalListItem>? _items;
  ListBuilder<JournalListItem> get items =>
      _$this._items ??= ListBuilder<JournalListItem>();
  set items(ListBuilder<JournalListItem>? items) => _$this._items = items;

  String? _nextCursor;
  String? get nextCursor => _$this._nextCursor;
  set nextCursor(String? nextCursor) => _$this._nextCursor = nextCursor;

  JournalListBuilder() {
    JournalList._defaults(this);
  }

  JournalListBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _items = $v.items.toBuilder();
      _nextCursor = $v.nextCursor;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(JournalList other) {
    _$v = other as _$JournalList;
  }

  @override
  void update(void Function(JournalListBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  JournalList build() => _build();

  _$JournalList _build() {
    _$JournalList _$result;
    try {
      _$result = _$v ??
          _$JournalList._(
            items: items.build(),
            nextCursor: nextCursor,
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'items';
        items.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'JournalList', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
