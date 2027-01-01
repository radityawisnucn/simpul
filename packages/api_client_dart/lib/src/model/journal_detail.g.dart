// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'journal_detail.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const JournalDetailTypeEnum _$journalDetailTypeEnum_INCOME =
    const JournalDetailTypeEnum._('INCOME');
const JournalDetailTypeEnum _$journalDetailTypeEnum_EXPENSE =
    const JournalDetailTypeEnum._('EXPENSE');
const JournalDetailTypeEnum _$journalDetailTypeEnum_ENVELOPE_TRANSFER =
    const JournalDetailTypeEnum._('ENVELOPE_TRANSFER');
const JournalDetailTypeEnum _$journalDetailTypeEnum_ALLOCATION =
    const JournalDetailTypeEnum._('ALLOCATION');
const JournalDetailTypeEnum _$journalDetailTypeEnum_ACCOUNT_TRANSFER =
    const JournalDetailTypeEnum._('ACCOUNT_TRANSFER');
const JournalDetailTypeEnum _$journalDetailTypeEnum_FX_TRANSFER =
    const JournalDetailTypeEnum._('FX_TRANSFER');
const JournalDetailTypeEnum _$journalDetailTypeEnum_ADJUSTMENT =
    const JournalDetailTypeEnum._('ADJUSTMENT');
const JournalDetailTypeEnum _$journalDetailTypeEnum_OPENING_BALANCE =
    const JournalDetailTypeEnum._('OPENING_BALANCE');
const JournalDetailTypeEnum _$journalDetailTypeEnum_REVERSAL =
    const JournalDetailTypeEnum._('REVERSAL');
const JournalDetailTypeEnum _$journalDetailTypeEnum_ASSET_SALE =
    const JournalDetailTypeEnum._('ASSET_SALE');

JournalDetailTypeEnum _$journalDetailTypeEnumValueOf(String name) {
  switch (name) {
    case 'INCOME':
      return _$journalDetailTypeEnum_INCOME;
    case 'EXPENSE':
      return _$journalDetailTypeEnum_EXPENSE;
    case 'ENVELOPE_TRANSFER':
      return _$journalDetailTypeEnum_ENVELOPE_TRANSFER;
    case 'ALLOCATION':
      return _$journalDetailTypeEnum_ALLOCATION;
    case 'ACCOUNT_TRANSFER':
      return _$journalDetailTypeEnum_ACCOUNT_TRANSFER;
    case 'FX_TRANSFER':
      return _$journalDetailTypeEnum_FX_TRANSFER;
    case 'ADJUSTMENT':
      return _$journalDetailTypeEnum_ADJUSTMENT;
    case 'OPENING_BALANCE':
      return _$journalDetailTypeEnum_OPENING_BALANCE;
    case 'REVERSAL':
      return _$journalDetailTypeEnum_REVERSAL;
    case 'ASSET_SALE':
      return _$journalDetailTypeEnum_ASSET_SALE;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<JournalDetailTypeEnum> _$journalDetailTypeEnumValues =
    BuiltSet<JournalDetailTypeEnum>(const <JournalDetailTypeEnum>[
  _$journalDetailTypeEnum_INCOME,
  _$journalDetailTypeEnum_EXPENSE,
  _$journalDetailTypeEnum_ENVELOPE_TRANSFER,
  _$journalDetailTypeEnum_ALLOCATION,
  _$journalDetailTypeEnum_ACCOUNT_TRANSFER,
  _$journalDetailTypeEnum_FX_TRANSFER,
  _$journalDetailTypeEnum_ADJUSTMENT,
  _$journalDetailTypeEnum_OPENING_BALANCE,
  _$journalDetailTypeEnum_REVERSAL,
  _$journalDetailTypeEnum_ASSET_SALE,
]);

Serializer<JournalDetailTypeEnum> _$journalDetailTypeEnumSerializer =
    _$JournalDetailTypeEnumSerializer();

class _$JournalDetailTypeEnumSerializer
    implements PrimitiveSerializer<JournalDetailTypeEnum> {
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
  final Iterable<Type> types = const <Type>[JournalDetailTypeEnum];
  @override
  final String wireName = 'JournalDetailTypeEnum';

  @override
  Object serialize(Serializers serializers, JournalDetailTypeEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  JournalDetailTypeEnum deserialize(Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      JournalDetailTypeEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$JournalDetail extends JournalDetail {
  @override
  final String id;
  @override
  final JournalDetailTypeEnum type;
  @override
  final DateTime occurredAt;
  @override
  final String? note;
  @override
  final String? categoryId;
  @override
  final String? recurringItemId;
  @override
  final String? fxRate;
  @override
  final BuiltList<JournalPosting> postings;
  @override
  final DateTime createdAt;
  @override
  final DateTime? reversedAt;
  @override
  final String? reversalOf;
  @override
  final String? reversedBy;
  @override
  final String? amendsId;
  @override
  final String? amendedBy;

  factory _$JournalDetail([void Function(JournalDetailBuilder)? updates]) =>
      (JournalDetailBuilder()..update(updates))._build();

  _$JournalDetail._(
      {required this.id,
      required this.type,
      required this.occurredAt,
      this.note,
      this.categoryId,
      this.recurringItemId,
      this.fxRate,
      required this.postings,
      required this.createdAt,
      this.reversedAt,
      this.reversalOf,
      this.reversedBy,
      this.amendsId,
      this.amendedBy})
      : super._();
  @override
  JournalDetail rebuild(void Function(JournalDetailBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  JournalDetailBuilder toBuilder() => JournalDetailBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is JournalDetail &&
        id == other.id &&
        type == other.type &&
        occurredAt == other.occurredAt &&
        note == other.note &&
        categoryId == other.categoryId &&
        recurringItemId == other.recurringItemId &&
        fxRate == other.fxRate &&
        postings == other.postings &&
        createdAt == other.createdAt &&
        reversedAt == other.reversedAt &&
        reversalOf == other.reversalOf &&
        reversedBy == other.reversedBy &&
        amendsId == other.amendsId &&
        amendedBy == other.amendedBy;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, type.hashCode);
    _$hash = $jc(_$hash, occurredAt.hashCode);
    _$hash = $jc(_$hash, note.hashCode);
    _$hash = $jc(_$hash, categoryId.hashCode);
    _$hash = $jc(_$hash, recurringItemId.hashCode);
    _$hash = $jc(_$hash, fxRate.hashCode);
    _$hash = $jc(_$hash, postings.hashCode);
    _$hash = $jc(_$hash, createdAt.hashCode);
    _$hash = $jc(_$hash, reversedAt.hashCode);
    _$hash = $jc(_$hash, reversalOf.hashCode);
    _$hash = $jc(_$hash, reversedBy.hashCode);
    _$hash = $jc(_$hash, amendsId.hashCode);
    _$hash = $jc(_$hash, amendedBy.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'JournalDetail')
          ..add('id', id)
          ..add('type', type)
          ..add('occurredAt', occurredAt)
          ..add('note', note)
          ..add('categoryId', categoryId)
          ..add('recurringItemId', recurringItemId)
          ..add('fxRate', fxRate)
          ..add('postings', postings)
          ..add('createdAt', createdAt)
          ..add('reversedAt', reversedAt)
          ..add('reversalOf', reversalOf)
          ..add('reversedBy', reversedBy)
          ..add('amendsId', amendsId)
          ..add('amendedBy', amendedBy))
        .toString();
  }
}

class JournalDetailBuilder
    implements Builder<JournalDetail, JournalDetailBuilder> {
  _$JournalDetail? _$v;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  JournalDetailTypeEnum? _type;
  JournalDetailTypeEnum? get type => _$this._type;
  set type(JournalDetailTypeEnum? type) => _$this._type = type;

  DateTime? _occurredAt;
  DateTime? get occurredAt => _$this._occurredAt;
  set occurredAt(DateTime? occurredAt) => _$this._occurredAt = occurredAt;

  String? _note;
  String? get note => _$this._note;
  set note(String? note) => _$this._note = note;

  String? _categoryId;
  String? get categoryId => _$this._categoryId;
  set categoryId(String? categoryId) => _$this._categoryId = categoryId;

  String? _recurringItemId;
  String? get recurringItemId => _$this._recurringItemId;
  set recurringItemId(String? recurringItemId) =>
      _$this._recurringItemId = recurringItemId;

  String? _fxRate;
  String? get fxRate => _$this._fxRate;
  set fxRate(String? fxRate) => _$this._fxRate = fxRate;

  ListBuilder<JournalPosting>? _postings;
  ListBuilder<JournalPosting> get postings =>
      _$this._postings ??= ListBuilder<JournalPosting>();
  set postings(ListBuilder<JournalPosting>? postings) =>
      _$this._postings = postings;

  DateTime? _createdAt;
  DateTime? get createdAt => _$this._createdAt;
  set createdAt(DateTime? createdAt) => _$this._createdAt = createdAt;

  DateTime? _reversedAt;
  DateTime? get reversedAt => _$this._reversedAt;
  set reversedAt(DateTime? reversedAt) => _$this._reversedAt = reversedAt;

  String? _reversalOf;
  String? get reversalOf => _$this._reversalOf;
  set reversalOf(String? reversalOf) => _$this._reversalOf = reversalOf;

  String? _reversedBy;
  String? get reversedBy => _$this._reversedBy;
  set reversedBy(String? reversedBy) => _$this._reversedBy = reversedBy;

  String? _amendsId;
  String? get amendsId => _$this._amendsId;
  set amendsId(String? amendsId) => _$this._amendsId = amendsId;

  String? _amendedBy;
  String? get amendedBy => _$this._amendedBy;
  set amendedBy(String? amendedBy) => _$this._amendedBy = amendedBy;

  JournalDetailBuilder() {
    JournalDetail._defaults(this);
  }

  JournalDetailBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _id = $v.id;
      _type = $v.type;
      _occurredAt = $v.occurredAt;
      _note = $v.note;
      _categoryId = $v.categoryId;
      _recurringItemId = $v.recurringItemId;
      _fxRate = $v.fxRate;
      _postings = $v.postings.toBuilder();
      _createdAt = $v.createdAt;
      _reversedAt = $v.reversedAt;
      _reversalOf = $v.reversalOf;
      _reversedBy = $v.reversedBy;
      _amendsId = $v.amendsId;
      _amendedBy = $v.amendedBy;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(JournalDetail other) {
    _$v = other as _$JournalDetail;
  }

  @override
  void update(void Function(JournalDetailBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  JournalDetail build() => _build();

  _$JournalDetail _build() {
    _$JournalDetail _$result;
    try {
      _$result = _$v ??
          _$JournalDetail._(
            id: BuiltValueNullFieldError.checkNotNull(
                id, r'JournalDetail', 'id'),
            type: BuiltValueNullFieldError.checkNotNull(
                type, r'JournalDetail', 'type'),
            occurredAt: BuiltValueNullFieldError.checkNotNull(
                occurredAt, r'JournalDetail', 'occurredAt'),
            note: note,
            categoryId: categoryId,
            recurringItemId: recurringItemId,
            fxRate: fxRate,
            postings: postings.build(),
            createdAt: BuiltValueNullFieldError.checkNotNull(
                createdAt, r'JournalDetail', 'createdAt'),
            reversedAt: reversedAt,
            reversalOf: reversalOf,
            reversedBy: reversedBy,
            amendsId: amendsId,
            amendedBy: amendedBy,
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'postings';
        postings.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'JournalDetail', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
