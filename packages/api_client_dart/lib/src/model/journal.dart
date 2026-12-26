//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:simpul_api/src/model/journal_posting.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'journal.g.dart';

/// Journal
///
/// Properties:
/// * [id] 
/// * [type] 
/// * [occurredAt] 
/// * [note] 
/// * [fxRate] - Implied IDR per USD of an FX_TRANSFER, a decimal string; absent on every other type.
/// * [postings] 
@BuiltValue()
abstract class Journal implements Built<Journal, JournalBuilder> {
  @BuiltValueField(wireName: r'id')
  String get id;

  @BuiltValueField(wireName: r'type')
  JournalTypeEnum get type;
  // enum typeEnum {  INCOME,  EXPENSE,  ENVELOPE_TRANSFER,  ALLOCATION,  ACCOUNT_TRANSFER,  FX_TRANSFER,  ADJUSTMENT,  OPENING_BALANCE,  REVERSAL,  ASSET_SALE,  };

  @BuiltValueField(wireName: r'occurredAt')
  DateTime get occurredAt;

  @BuiltValueField(wireName: r'note')
  String? get note;

  /// Implied IDR per USD of an FX_TRANSFER, a decimal string; absent on every other type.
  @BuiltValueField(wireName: r'fxRate')
  String? get fxRate;

  @BuiltValueField(wireName: r'postings')
  BuiltList<JournalPosting> get postings;

  Journal._();

  factory Journal([void updates(JournalBuilder b)]) = _$Journal;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(JournalBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<Journal> get serializer => _$JournalSerializer();
}

class _$JournalSerializer implements PrimitiveSerializer<Journal> {
  @override
  final Iterable<Type> types = const [Journal, _$Journal];

  @override
  final String wireName = r'Journal';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    Journal object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'id';
    yield serializers.serialize(
      object.id,
      specifiedType: const FullType(String),
    );
    yield r'type';
    yield serializers.serialize(
      object.type,
      specifiedType: const FullType(JournalTypeEnum),
    );
    yield r'occurredAt';
    yield serializers.serialize(
      object.occurredAt,
      specifiedType: const FullType(DateTime),
    );
    yield r'note';
    yield object.note == null ? null : serializers.serialize(
      object.note,
      specifiedType: const FullType.nullable(String),
    );
    if (object.fxRate != null) {
      yield r'fxRate';
      yield serializers.serialize(
        object.fxRate,
        specifiedType: const FullType.nullable(String),
      );
    }
    yield r'postings';
    yield serializers.serialize(
      object.postings,
      specifiedType: const FullType(BuiltList, [FullType(JournalPosting)]),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    Journal object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required JournalBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.id = valueDes;
          break;
        case r'type':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(JournalTypeEnum),
          ) as JournalTypeEnum;
          result.type = valueDes;
          break;
        case r'occurredAt':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(DateTime),
          ) as DateTime;
          result.occurredAt = valueDes;
          break;
        case r'note':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.note = valueDes;
          break;
        case r'fxRate':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.fxRate = valueDes;
          break;
        case r'postings':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(JournalPosting)]),
          ) as BuiltList<JournalPosting>;
          result.postings.replace(valueDes);
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  Journal deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = JournalBuilder();
    final serializedList = (serialized as Iterable<Object?>).toList();
    final unhandled = <Object?>[];
    _deserializeProperties(
      serializers,
      serialized,
      specifiedType: specifiedType,
      serializedList: serializedList,
      unhandled: unhandled,
      result: result,
    );
    return result.build();
  }
}


class JournalTypeEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'INCOME')
  static const JournalTypeEnum INCOME = _$journalTypeEnum_INCOME;
  @BuiltValueEnumConst(wireName: r'EXPENSE')
  static const JournalTypeEnum EXPENSE = _$journalTypeEnum_EXPENSE;
  @BuiltValueEnumConst(wireName: r'ENVELOPE_TRANSFER')
  static const JournalTypeEnum ENVELOPE_TRANSFER = _$journalTypeEnum_ENVELOPE_TRANSFER;
  @BuiltValueEnumConst(wireName: r'ALLOCATION')
  static const JournalTypeEnum ALLOCATION = _$journalTypeEnum_ALLOCATION;
  @BuiltValueEnumConst(wireName: r'ACCOUNT_TRANSFER')
  static const JournalTypeEnum ACCOUNT_TRANSFER = _$journalTypeEnum_ACCOUNT_TRANSFER;
  @BuiltValueEnumConst(wireName: r'FX_TRANSFER')
  static const JournalTypeEnum FX_TRANSFER = _$journalTypeEnum_FX_TRANSFER;
  @BuiltValueEnumConst(wireName: r'ADJUSTMENT')
  static const JournalTypeEnum ADJUSTMENT = _$journalTypeEnum_ADJUSTMENT;
  @BuiltValueEnumConst(wireName: r'OPENING_BALANCE')
  static const JournalTypeEnum OPENING_BALANCE = _$journalTypeEnum_OPENING_BALANCE;
  @BuiltValueEnumConst(wireName: r'REVERSAL')
  static const JournalTypeEnum REVERSAL = _$journalTypeEnum_REVERSAL;
  @BuiltValueEnumConst(wireName: r'ASSET_SALE')
  static const JournalTypeEnum ASSET_SALE = _$journalTypeEnum_ASSET_SALE;

  static Serializer<JournalTypeEnum> get serializer => _$journalTypeEnumSerializer;

  const JournalTypeEnum._(String name): super(name);

  static BuiltSet<JournalTypeEnum> get values => _$journalTypeEnumValues;
  static JournalTypeEnum valueOf(String name) => _$journalTypeEnumValueOf(name);
}

