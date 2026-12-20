// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'recurring_item_list.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$RecurringItemList extends RecurringItemList {
  @override
  final BuiltList<RecurringItem> items;
  @override
  final Currency currency;
  @override
  final int monthlyTotalMinor;
  @override
  final bool monthlyTotalExcludesForeign;

  factory _$RecurringItemList(
          [void Function(RecurringItemListBuilder)? updates]) =>
      (RecurringItemListBuilder()..update(updates))._build();

  _$RecurringItemList._(
      {required this.items,
      required this.currency,
      required this.monthlyTotalMinor,
      required this.monthlyTotalExcludesForeign})
      : super._();
  @override
  RecurringItemList rebuild(void Function(RecurringItemListBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  RecurringItemListBuilder toBuilder() =>
      RecurringItemListBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is RecurringItemList &&
        items == other.items &&
        currency == other.currency &&
        monthlyTotalMinor == other.monthlyTotalMinor &&
        monthlyTotalExcludesForeign == other.monthlyTotalExcludesForeign;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, items.hashCode);
    _$hash = $jc(_$hash, currency.hashCode);
    _$hash = $jc(_$hash, monthlyTotalMinor.hashCode);
    _$hash = $jc(_$hash, monthlyTotalExcludesForeign.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'RecurringItemList')
          ..add('items', items)
          ..add('currency', currency)
          ..add('monthlyTotalMinor', monthlyTotalMinor)
          ..add('monthlyTotalExcludesForeign', monthlyTotalExcludesForeign))
        .toString();
  }
}

class RecurringItemListBuilder
    implements Builder<RecurringItemList, RecurringItemListBuilder> {
  _$RecurringItemList? _$v;

  ListBuilder<RecurringItem>? _items;
  ListBuilder<RecurringItem> get items =>
      _$this._items ??= ListBuilder<RecurringItem>();
  set items(ListBuilder<RecurringItem>? items) => _$this._items = items;

  Currency? _currency;
  Currency? get currency => _$this._currency;
  set currency(Currency? currency) => _$this._currency = currency;

  int? _monthlyTotalMinor;
  int? get monthlyTotalMinor => _$this._monthlyTotalMinor;
  set monthlyTotalMinor(int? monthlyTotalMinor) =>
      _$this._monthlyTotalMinor = monthlyTotalMinor;

  bool? _monthlyTotalExcludesForeign;
  bool? get monthlyTotalExcludesForeign => _$this._monthlyTotalExcludesForeign;
  set monthlyTotalExcludesForeign(bool? monthlyTotalExcludesForeign) =>
      _$this._monthlyTotalExcludesForeign = monthlyTotalExcludesForeign;

  RecurringItemListBuilder() {
    RecurringItemList._defaults(this);
  }

  RecurringItemListBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _items = $v.items.toBuilder();
      _currency = $v.currency;
      _monthlyTotalMinor = $v.monthlyTotalMinor;
      _monthlyTotalExcludesForeign = $v.monthlyTotalExcludesForeign;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(RecurringItemList other) {
    _$v = other as _$RecurringItemList;
  }

  @override
  void update(void Function(RecurringItemListBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  RecurringItemList build() => _build();

  _$RecurringItemList _build() {
    _$RecurringItemList _$result;
    try {
      _$result = _$v ??
          _$RecurringItemList._(
            items: items.build(),
            currency: BuiltValueNullFieldError.checkNotNull(
                currency, r'RecurringItemList', 'currency'),
            monthlyTotalMinor: BuiltValueNullFieldError.checkNotNull(
                monthlyTotalMinor, r'RecurringItemList', 'monthlyTotalMinor'),
            monthlyTotalExcludesForeign: BuiltValueNullFieldError.checkNotNull(
                monthlyTotalExcludesForeign,
                r'RecurringItemList',
                'monthlyTotalExcludesForeign'),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'items';
        items.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'RecurringItemList', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
