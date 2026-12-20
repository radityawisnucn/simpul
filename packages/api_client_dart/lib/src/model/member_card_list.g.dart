// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'member_card_list.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$MemberCardList extends MemberCardList {
  @override
  final BuiltList<MemberCard> items;

  factory _$MemberCardList([void Function(MemberCardListBuilder)? updates]) =>
      (MemberCardListBuilder()..update(updates))._build();

  _$MemberCardList._({required this.items}) : super._();
  @override
  MemberCardList rebuild(void Function(MemberCardListBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  MemberCardListBuilder toBuilder() => MemberCardListBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is MemberCardList && items == other.items;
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
    return (newBuiltValueToStringHelper(r'MemberCardList')..add('items', items))
        .toString();
  }
}

class MemberCardListBuilder
    implements Builder<MemberCardList, MemberCardListBuilder> {
  _$MemberCardList? _$v;

  ListBuilder<MemberCard>? _items;
  ListBuilder<MemberCard> get items =>
      _$this._items ??= ListBuilder<MemberCard>();
  set items(ListBuilder<MemberCard>? items) => _$this._items = items;

  MemberCardListBuilder() {
    MemberCardList._defaults(this);
  }

  MemberCardListBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _items = $v.items.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(MemberCardList other) {
    _$v = other as _$MemberCardList;
  }

  @override
  void update(void Function(MemberCardListBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  MemberCardList build() => _build();

  _$MemberCardList _build() {
    _$MemberCardList _$result;
    try {
      _$result = _$v ??
          _$MemberCardList._(
            items: items.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'items';
        items.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'MemberCardList', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
