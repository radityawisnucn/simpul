// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'envelope_list.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$EnvelopeList extends EnvelopeList {
  @override
  final BuiltList<Envelope> items;
  @override
  final Money total;

  factory _$EnvelopeList([void Function(EnvelopeListBuilder)? updates]) =>
      (EnvelopeListBuilder()..update(updates))._build();

  _$EnvelopeList._({required this.items, required this.total}) : super._();
  @override
  EnvelopeList rebuild(void Function(EnvelopeListBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  EnvelopeListBuilder toBuilder() => EnvelopeListBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is EnvelopeList &&
        items == other.items &&
        total == other.total;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, items.hashCode);
    _$hash = $jc(_$hash, total.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'EnvelopeList')
          ..add('items', items)
          ..add('total', total))
        .toString();
  }
}

class EnvelopeListBuilder
    implements Builder<EnvelopeList, EnvelopeListBuilder> {
  _$EnvelopeList? _$v;

  ListBuilder<Envelope>? _items;
  ListBuilder<Envelope> get items => _$this._items ??= ListBuilder<Envelope>();
  set items(ListBuilder<Envelope>? items) => _$this._items = items;

  MoneyBuilder? _total;
  MoneyBuilder get total => _$this._total ??= MoneyBuilder();
  set total(MoneyBuilder? total) => _$this._total = total;

  EnvelopeListBuilder() {
    EnvelopeList._defaults(this);
  }

  EnvelopeListBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _items = $v.items.toBuilder();
      _total = $v.total.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(EnvelopeList other) {
    _$v = other as _$EnvelopeList;
  }

  @override
  void update(void Function(EnvelopeListBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  EnvelopeList build() => _build();

  _$EnvelopeList _build() {
    _$EnvelopeList _$result;
    try {
      _$result = _$v ??
          _$EnvelopeList._(
            items: items.build(),
            total: total.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'items';
        items.build();
        _$failedField = 'total';
        total.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'EnvelopeList', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
