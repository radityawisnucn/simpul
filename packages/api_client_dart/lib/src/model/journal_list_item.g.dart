// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'journal_list_item.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const JournalListItemTypeEnum _$journalListItemTypeEnum_INCOME =
    const JournalListItemTypeEnum._('INCOME');
const JournalListItemTypeEnum _$journalListItemTypeEnum_EXPENSE =
    const JournalListItemTypeEnum._('EXPENSE');
const JournalListItemTypeEnum _$journalListItemTypeEnum_ENVELOPE_TRANSFER =
    const JournalListItemTypeEnum._('ENVELOPE_TRANSFER');
const JournalListItemTypeEnum _$journalListItemTypeEnum_ALLOCATION =
    const JournalListItemTypeEnum._('ALLOCATION');
const JournalListItemTypeEnum _$journalListItemTypeEnum_ACCOUNT_TRANSFER =
    const JournalListItemTypeEnum._('ACCOUNT_TRANSFER');
const JournalListItemTypeEnum _$journalListItemTypeEnum_FX_TRANSFER =
    const JournalListItemTypeEnum._('FX_TRANSFER');
const JournalListItemTypeEnum _$journalListItemTypeEnum_ADJUSTMENT =
    const JournalListItemTypeEnum._('ADJUSTMENT');
const JournalListItemTypeEnum _$journalListItemTypeEnum_OPENING_BALANCE =
    const JournalListItemTypeEnum._('OPENING_BALANCE');
const JournalListItemTypeEnum _$journalListItemTypeEnum_REVERSAL =
    const JournalListItemTypeEnum._('REVERSAL');
const JournalListItemTypeEnum _$journalListItemTypeEnum_ASSET_SALE =
    const JournalListItemTypeEnum._('ASSET_SALE');

JournalListItemTypeEnum _$journalListItemTypeEnumValueOf(String name) {
  switch (name) {
    case 'INCOME':
      return _$journalListItemTypeEnum_INCOME;
    case 'EXPENSE':
      return _$journalListItemTypeEnum_EXPENSE;
    case 'ENVELOPE_TRANSFER':
      return _$journalListItemTypeEnum_ENVELOPE_TRANSFER;
    case 'ALLOCATION':
      return _$journalListItemTypeEnum_ALLOCATION;
    case 'ACCOUNT_TRANSFER':
      return _$journalListItemTypeEnum_ACCOUNT_TRANSFER;
    case 'FX_TRANSFER':
      return _$journalListItemTypeEnum_FX_TRANSFER;
    case 'ADJUSTMENT':
      return _$journalListItemTypeEnum_ADJUSTMENT;
    case 'OPENING_BALANCE':
      return _$journalListItemTypeEnum_OPENING_BALANCE;
    case 'REVERSAL':
      return _$journalListItemTypeEnum_REVERSAL;
    case 'ASSET_SALE':
      return _$journalListItemTypeEnum_ASSET_SALE;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<JournalListItemTypeEnum> _$journalListItemTypeEnumValues =
    BuiltSet<JournalListItemTypeEnum>(const <JournalListItemTypeEnum>[
  _$journalListItemTypeEnum_INCOME,
  _$journalListItemTypeEnum_EXPENSE,
  _$journalListItemTypeEnum_ENVELOPE_TRANSFER,
  _$journalListItemTypeEnum_ALLOCATION,
  _$journalListItemTypeEnum_ACCOUNT_TRANSFER,
  _$journalListItemTypeEnum_FX_TRANSFER,
  _$journalListItemTypeEnum_ADJUSTMENT,
  _$journalListItemTypeEnum_OPENING_BALANCE,
  _$journalListItemTypeEnum_REVERSAL,
  _$journalListItemTypeEnum_ASSET_SALE,
]);

Serializer<JournalListItemTypeEnum> _$journalListItemTypeEnumSerializer =
    _$JournalListItemTypeEnumSerializer();

class _$JournalListItemTypeEnumSerializer
    implements PrimitiveSerializer<JournalListItemTypeEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'INCOME': 'INCOME',
    'EXPENSE': 'EXPENSE',
    'ENVELOPE_TRANSFER': 'ENVELOPE_TRANSFER',
    'ALLOCATION': 'ALLOCATION',
    'ACCOUNT_TRANSFER': 'ACCOUNT_TRANSFER',
    'FX_TRANSFER': 'FX_TRANSFER',
    'ADJUSTMENT': 'ADJUSTMENT',
    'OPENING_BALANCE': 'OPENING_BALANCE',
    'REVERSAL': 'REVERSAL',
    'ASSET_SALE': 'ASSET_SALE',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'INCOME': 'INCOME',
    'EXPENSE': 'EXPENSE',
    'ENVELOPE_TRANSFER': 'ENVELOPE_TRANSFER',
    'ALLOCATION': 'ALLOCATION',
    'ACCOUNT_TRANSFER': 'ACCOUNT_TRANSFER',
    'FX_TRANSFER': 'FX_TRANSFER',
    'ADJUSTMENT': 'ADJUSTMENT',
    'OPENING_BALANCE': 'OPENING_BALANCE',
    'REVERSAL': 'REVERSAL',
    'ASSET_SALE': 'ASSET_SALE',
  };

  @override
  final Iterable<Type> types = const <Type>[JournalListItemTypeEnum];
  @override
  final String wireName = 'JournalListItemTypeEnum';

  @override
  Object serialize(Serializers serializers, JournalListItemTypeEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  JournalListItemTypeEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      JournalListItemTypeEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$JournalListItem extends JournalListItem {
  @override
  final String id;
  @override
  final JournalListItemTypeEnum type;
  @override
  final DateTime occurredAt;
  @override
  final String? note;
  @override
  final BuiltList<JournalPosting> postings;
  @override
  final DateTime? reversedAt;
  @override
  final String? reversalOf;
  @override
  final int? originalAmountMinor;
  @override
  final String? originalCurrency;
  @override
  final int? runningBalanceMinor;

  factory _$JournalListItem([void Function(JournalListItemBuilder)? updates]) =>
      (JournalListItemBuilder()..update(updates))._build();

  _$JournalListItem._(
      {required this.id,
      required this.type,
      required this.occurredAt,
      this.note,
      required this.postings,
      this.reversedAt,
      this.reversalOf,
      this.originalAmountMinor,
      this.originalCurrency,
      this.runningBalanceMinor})
      : super._();
  @override
  JournalListItem rebuild(void Function(JournalListItemBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  JournalListItemBuilder toBuilder() => JournalListItemBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is JournalListItem &&
        id == other.id &&
        type == other.type &&
        occurredAt == other.occurredAt &&
        note == other.note &&
        postings == other.postings &&
        reversedAt == other.reversedAt &&
        reversalOf == other.reversalOf &&
        originalAmountMinor == other.originalAmountMinor &&
        originalCurrency == other.originalCurrency &&
        runningBalanceMinor == other.runningBalanceMinor;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, type.hashCode);
    _$hash = $jc(_$hash, occurredAt.hashCode);
    _$hash = $jc(_$hash, note.hashCode);
    _$hash = $jc(_$hash, postings.hashCode);
    _$hash = $jc(_$hash, reversedAt.hashCode);
    _$hash = $jc(_$hash, reversalOf.hashCode);
    _$hash = $jc(_$hash, originalAmountMinor.hashCode);
    _$hash = $jc(_$hash, originalCurrency.hashCode);
    _$hash = $jc(_$hash, runningBalanceMinor.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'JournalListItem')
          ..add('id', id)
          ..add('type', type)
          ..add('occurredAt', occurredAt)
          ..add('note', note)
          ..add('postings', postings)
          ..add('reversedAt', reversedAt)
          ..add('reversalOf', reversalOf)
          ..add('originalAmountMinor', originalAmountMinor)
          ..add('originalCurrency', originalCurrency)
          ..add('runningBalanceMinor', runningBalanceMinor))
        .toString();
  }
}

class JournalListItemBuilder
    implements Builder<JournalListItem, JournalListItemBuilder> {
  _$JournalListItem? _$v;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  JournalListItemTypeEnum? _type;
  JournalListItemTypeEnum? get type => _$this._type;
  set type(JournalListItemTypeEnum? type) => _$this._type = type;

  DateTime? _occurredAt;
  DateTime? get occurredAt => _$this._occurredAt;
  set occurredAt(DateTime? occurredAt) => _$this._occurredAt = occurredAt;

  String? _note;
  String? get note => _$this._note;
  set note(String? note) => _$this._note = note;

  ListBuilder<JournalPosting>? _postings;
  ListBuilder<JournalPosting> get postings =>
      _$this._postings ??= ListBuilder<JournalPosting>();
  set postings(ListBuilder<JournalPosting>? postings) =>
      _$this._postings = postings;

  DateTime? _reversedAt;
  DateTime? get reversedAt => _$this._reversedAt;
  set reversedAt(DateTime? reversedAt) => _$this._reversedAt = reversedAt;

  String? _reversalOf;
  String? get reversalOf => _$this._reversalOf;
  set reversalOf(String? reversalOf) => _$this._reversalOf = reversalOf;

  int? _originalAmountMinor;
  int? get originalAmountMinor => _$this._originalAmountMinor;
  set originalAmountMinor(int? originalAmountMinor) =>
      _$this._originalAmountMinor = originalAmountMinor;

  String? _originalCurrency;
  String? get originalCurrency => _$this._originalCurrency;
  set originalCurrency(String? originalCurrency) =>
      _$this._originalCurrency = originalCurrency;

  int? _runningBalanceMinor;
  int? get runningBalanceMinor => _$this._runningBalanceMinor;
  set runningBalanceMinor(int? runningBalanceMinor) =>
      _$this._runningBalanceMinor = runningBalanceMinor;

  JournalListItemBuilder() {
    JournalListItem._defaults(this);
  }

  JournalListItemBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _id = $v.id;
      _type = $v.type;
      _occurredAt = $v.occurredAt;
      _note = $v.note;
      _postings = $v.postings.toBuilder();
      _reversedAt = $v.reversedAt;
      _reversalOf = $v.reversalOf;
      _originalAmountMinor = $v.originalAmountMinor;
      _originalCurrency = $v.originalCurrency;
      _runningBalanceMinor = $v.runningBalanceMinor;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(JournalListItem other) {
    _$v = other as _$JournalListItem;
  }

  @override
  void update(void Function(JournalListItemBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  JournalListItem build() => _build();

  _$JournalListItem _build() {
    _$JournalListItem _$result;
    try {
      _$result = _$v ??
          _$JournalListItem._(
            id: BuiltValueNullFieldError.checkNotNull(
                id, r'JournalListItem', 'id'),
            type: BuiltValueNullFieldError.checkNotNull(
                type, r'JournalListItem', 'type'),
            occurredAt: BuiltValueNullFieldError.checkNotNull(
                occurredAt, r'JournalListItem', 'occurredAt'),
            note: note,
            postings: postings.build(),
            reversedAt: reversedAt,
            reversalOf: reversalOf,
            originalAmountMinor: originalAmountMinor,
            originalCurrency: originalCurrency,
            runningBalanceMinor: runningBalanceMinor,
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'postings';
        postings.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'JournalListItem', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
