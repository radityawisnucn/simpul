// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'journal.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const JournalTypeEnum _$journalTypeEnum_INCOME =
    const JournalTypeEnum._('INCOME');
const JournalTypeEnum _$journalTypeEnum_EXPENSE =
    const JournalTypeEnum._('EXPENSE');
const JournalTypeEnum _$journalTypeEnum_ENVELOPE_TRANSFER =
    const JournalTypeEnum._('ENVELOPE_TRANSFER');
const JournalTypeEnum _$journalTypeEnum_ALLOCATION =
    const JournalTypeEnum._('ALLOCATION');
const JournalTypeEnum _$journalTypeEnum_ACCOUNT_TRANSFER =
    const JournalTypeEnum._('ACCOUNT_TRANSFER');
const JournalTypeEnum _$journalTypeEnum_FX_TRANSFER =
    const JournalTypeEnum._('FX_TRANSFER');
const JournalTypeEnum _$journalTypeEnum_ADJUSTMENT =
    const JournalTypeEnum._('ADJUSTMENT');
const JournalTypeEnum _$journalTypeEnum_OPENING_BALANCE =
    const JournalTypeEnum._('OPENING_BALANCE');
const JournalTypeEnum _$journalTypeEnum_REVERSAL =
    const JournalTypeEnum._('REVERSAL');
const JournalTypeEnum _$journalTypeEnum_ASSET_SALE =
    const JournalTypeEnum._('ASSET_SALE');

JournalTypeEnum _$journalTypeEnumValueOf(String name) {
  switch (name) {
    case 'INCOME':
      return _$journalTypeEnum_INCOME;
    case 'EXPENSE':
      return _$journalTypeEnum_EXPENSE;
    case 'ENVELOPE_TRANSFER':
      return _$journalTypeEnum_ENVELOPE_TRANSFER;
    case 'ALLOCATION':
      return _$journalTypeEnum_ALLOCATION;
    case 'ACCOUNT_TRANSFER':
      return _$journalTypeEnum_ACCOUNT_TRANSFER;
    case 'FX_TRANSFER':
      return _$journalTypeEnum_FX_TRANSFER;
    case 'ADJUSTMENT':
      return _$journalTypeEnum_ADJUSTMENT;
    case 'OPENING_BALANCE':
      return _$journalTypeEnum_OPENING_BALANCE;
    case 'REVERSAL':
      return _$journalTypeEnum_REVERSAL;
    case 'ASSET_SALE':
      return _$journalTypeEnum_ASSET_SALE;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<JournalTypeEnum> _$journalTypeEnumValues =
    BuiltSet<JournalTypeEnum>(const <JournalTypeEnum>[
  _$journalTypeEnum_INCOME,
  _$journalTypeEnum_EXPENSE,
  _$journalTypeEnum_ENVELOPE_TRANSFER,
  _$journalTypeEnum_ALLOCATION,
  _$journalTypeEnum_ACCOUNT_TRANSFER,
  _$journalTypeEnum_FX_TRANSFER,
  _$journalTypeEnum_ADJUSTMENT,
  _$journalTypeEnum_OPENING_BALANCE,
  _$journalTypeEnum_REVERSAL,
  _$journalTypeEnum_ASSET_SALE,
]);

Serializer<JournalTypeEnum> _$journalTypeEnumSerializer =
    _$JournalTypeEnumSerializer();

class _$JournalTypeEnumSerializer
    implements PrimitiveSerializer<JournalTypeEnum> {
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
  final Iterable<Type> types = const <Type>[JournalTypeEnum];
  @override
  final String wireName = 'JournalTypeEnum';

  @override
  Object serialize(Serializers serializers, JournalTypeEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  JournalTypeEnum deserialize(Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      JournalTypeEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$Journal extends Journal {
  @override
  final String id;
  @override
  final JournalTypeEnum type;
  @override
  final DateTime occurredAt;
  @override
  final String? note;
  @override
  final String? fxRate;
  @override
  final BuiltList<JournalPosting> postings;

  factory _$Journal([void Function(JournalBuilder)? updates]) =>
      (JournalBuilder()..update(updates))._build();

  _$Journal._(
      {required this.id,
      required this.type,
      required this.occurredAt,
      this.note,
      this.fxRate,
      required this.postings})
      : super._();
  @override
  Journal rebuild(void Function(JournalBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  JournalBuilder toBuilder() => JournalBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is Journal &&
        id == other.id &&
        type == other.type &&
        occurredAt == other.occurredAt &&
        note == other.note &&
        fxRate == other.fxRate &&
        postings == other.postings;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, type.hashCode);
    _$hash = $jc(_$hash, occurredAt.hashCode);
    _$hash = $jc(_$hash, note.hashCode);
    _$hash = $jc(_$hash, fxRate.hashCode);
    _$hash = $jc(_$hash, postings.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'Journal')
          ..add('id', id)
          ..add('type', type)
          ..add('occurredAt', occurredAt)
          ..add('note', note)
          ..add('fxRate', fxRate)
          ..add('postings', postings))
        .toString();
  }
}

class JournalBuilder implements Builder<Journal, JournalBuilder> {
  _$Journal? _$v;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  JournalTypeEnum? _type;
  JournalTypeEnum? get type => _$this._type;
  set type(JournalTypeEnum? type) => _$this._type = type;

  DateTime? _occurredAt;
  DateTime? get occurredAt => _$this._occurredAt;
  set occurredAt(DateTime? occurredAt) => _$this._occurredAt = occurredAt;

  String? _note;
  String? get note => _$this._note;
  set note(String? note) => _$this._note = note;

  String? _fxRate;
  String? get fxRate => _$this._fxRate;
  set fxRate(String? fxRate) => _$this._fxRate = fxRate;

  ListBuilder<JournalPosting>? _postings;
  ListBuilder<JournalPosting> get postings =>
      _$this._postings ??= ListBuilder<JournalPosting>();
  set postings(ListBuilder<JournalPosting>? postings) =>
      _$this._postings = postings;

  JournalBuilder() {
    Journal._defaults(this);
  }

  JournalBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _id = $v.id;
      _type = $v.type;
      _occurredAt = $v.occurredAt;
      _note = $v.note;
      _fxRate = $v.fxRate;
      _postings = $v.postings.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(Journal other) {
    _$v = other as _$Journal;
  }

  @override
  void update(void Function(JournalBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  Journal build() => _build();

  _$Journal _build() {
    _$Journal _$result;
    try {
      _$result = _$v ??
          _$Journal._(
            id: BuiltValueNullFieldError.checkNotNull(id, r'Journal', 'id'),
            type:
                BuiltValueNullFieldError.checkNotNull(type, r'Journal', 'type'),
            occurredAt: BuiltValueNullFieldError.checkNotNull(
                occurredAt, r'Journal', 'occurredAt'),
            note: note,
            fxRate: fxRate,
            postings: postings.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'postings';
        postings.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'Journal', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
