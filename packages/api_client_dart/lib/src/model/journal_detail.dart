//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:simpul_api/src/model/journal_posting.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'journal_detail.g.dart';

/// A Journal plus its links to the corrections around it (FR-TXN-08).
///
/// Properties:
/// * [id] 
/// * [type] 
/// * [occurredAt] 
/// * [note] 
/// * [categoryId] - INCOME and EXPENSE journals, and the REVERSAL of one, may carry a category (BR-10).
/// * [recurringItemId] - The recurring item this journal settled; null when it was never settled from one or the item was deleted.
/// * [fxRate] - Implied IDR per USD of an FX_TRANSFER, a decimal string; null on every other type.
/// * [postings] 
/// * [createdAt] 
/// * [reversedAt] - Set once, when the journal is voided or amended.
/// * [reversalOf] - On a REVERSAL, the journal it mirrors.
/// * [reversedBy] - The REVERSAL that mirrors this journal.
/// * [amendsId] - The journal this one replaces.
/// * [amendedBy] - The journal that replaces this one.
@BuiltValue()
abstract class JournalDetail implements Built<JournalDetail, JournalDetailBuilder> {
  @BuiltValueField(wireName: r'id')
  String get id;

  @BuiltValueField(wireName: r'type')
  JournalDetailTypeEnum get type;
  // enum typeEnum {  INCOME,  EXPENSE,  ENVELOPE_TRANSFER,  ALLOCATION,  ACCOUNT_TRANSFER,  FX_TRANSFER,  ADJUSTMENT,  OPENING_BALANCE,  REVERSAL,  ASSET_SALE,  };

  @BuiltValueField(wireName: r'occurredAt')
  DateTime get occurredAt;

  @BuiltValueField(wireName: r'note')
  String? get note;

  /// INCOME and EXPENSE journals, and the REVERSAL of one, may carry a category (BR-10).
  @BuiltValueField(wireName: r'categoryId')
  String? get categoryId;

  /// The recurring item this journal settled; null when it was never settled from one or the item was deleted.
  @BuiltValueField(wireName: r'recurringItemId')
  String? get recurringItemId;

  /// Implied IDR per USD of an FX_TRANSFER, a decimal string; null on every other type.
  @BuiltValueField(wireName: r'fxRate')
  String? get fxRate;

  @BuiltValueField(wireName: r'postings')
  BuiltList<JournalPosting> get postings;

  @BuiltValueField(wireName: r'createdAt')
  DateTime get createdAt;

  /// Set once, when the journal is voided or amended.
  @BuiltValueField(wireName: r'reversedAt')
  DateTime? get reversedAt;

  /// On a REVERSAL, the journal it mirrors.
  @BuiltValueField(wireName: r'reversalOf')
  String? get reversalOf;

  /// The REVERSAL that mirrors this journal.
  @BuiltValueField(wireName: r'reversedBy')
  String? get reversedBy;

  /// The journal this one replaces.
  @BuiltValueField(wireName: r'amendsId')
  String? get amendsId;

  /// The journal that replaces this one.
  @BuiltValueField(wireName: r'amendedBy')
  String? get amendedBy;

  JournalDetail._();

  factory JournalDetail([void updates(JournalDetailBuilder b)]) = _$JournalDetail;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(JournalDetailBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<JournalDetail> get serializer => _$JournalDetailSerializer();
}

class _$JournalDetailSerializer implements PrimitiveSerializer<JournalDetail> {
  @override
  final Iterable<Type> types = const [JournalDetail, _$JournalDetail];

  @override
  final String wireName = r'JournalDetail';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    JournalDetail object, {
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
      specifiedType: const FullType(JournalDetailTypeEnum),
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
    yield r'categoryId';
    yield object.categoryId == null ? null : serializers.serialize(
      object.categoryId,
      specifiedType: const FullType.nullable(String),
    );
    yield r'recurringItemId';
    yield object.recurringItemId == null ? null : serializers.serialize(
      object.recurringItemId,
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
    yield r'createdAt';
    yield serializers.serialize(
      object.createdAt,
      specifiedType: const FullType(DateTime),
    );
    yield r'reversedAt';
    yield object.reversedAt == null ? null : serializers.serialize(
      object.reversedAt,
      specifiedType: const FullType.nullable(DateTime),
    );
    yield r'reversalOf';
    yield object.reversalOf == null ? null : serializers.serialize(
      object.reversalOf,
      specifiedType: const FullType.nullable(String),
    );
    yield r'reversedBy';
    yield object.reversedBy == null ? null : serializers.serialize(
      object.reversedBy,
      specifiedType: const FullType.nullable(String),
    );
    yield r'amendsId';
    yield object.amendsId == null ? null : serializers.serialize(
      object.amendsId,
      specifiedType: const FullType.nullable(String),
    );
    yield r'amendedBy';
    yield object.amendedBy == null ? null : serializers.serialize(
      object.amendedBy,
      specifiedType: const FullType.nullable(String),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    JournalDetail object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required JournalDetailBuilder result,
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
            specifiedType: const FullType(JournalDetailTypeEnum),
          ) as JournalDetailTypeEnum;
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
        case r'categoryId':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.categoryId = valueDes;
          break;
        case r'recurringItemId':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.recurringItemId = valueDes;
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
        case r'createdAt':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(DateTime),
          ) as DateTime;
          result.createdAt = valueDes;
          break;
        case r'reversedAt':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(DateTime),
          ) as DateTime?;
          if (valueDes == null) continue;
          result.reversedAt = valueDes;
          break;
        case r'reversalOf':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.reversalOf = valueDes;
          break;
        case r'reversedBy':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.reversedBy = valueDes;
          break;
        case r'amendsId':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.amendsId = valueDes;
          break;
        case r'amendedBy':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.amendedBy = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  JournalDetail deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = JournalDetailBuilder();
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


class JournalDetailTypeEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'INCOME')
  static const JournalDetailTypeEnum INCOME = _$journalDetailTypeEnum_INCOME;
  @BuiltValueEnumConst(wireName: r'EXPENSE')
  static const JournalDetailTypeEnum EXPENSE = _$journalDetailTypeEnum_EXPENSE;
  @BuiltValueEnumConst(wireName: r'ENVELOPE_TRANSFER')
  static const JournalDetailTypeEnum ENVELOPE_TRANSFER = _$journalDetailTypeEnum_ENVELOPE_TRANSFER;
  @BuiltValueEnumConst(wireName: r'ALLOCATION')
  static const JournalDetailTypeEnum ALLOCATION = _$journalDetailTypeEnum_ALLOCATION;
  @BuiltValueEnumConst(wireName: r'ACCOUNT_TRANSFER')
  static const JournalDetailTypeEnum ACCOUNT_TRANSFER = _$journalDetailTypeEnum_ACCOUNT_TRANSFER;
  @BuiltValueEnumConst(wireName: r'FX_TRANSFER')
  static const JournalDetailTypeEnum FX_TRANSFER = _$journalDetailTypeEnum_FX_TRANSFER;
  @BuiltValueEnumConst(wireName: r'ADJUSTMENT')
  static const JournalDetailTypeEnum ADJUSTMENT = _$journalDetailTypeEnum_ADJUSTMENT;
  @BuiltValueEnumConst(wireName: r'OPENING_BALANCE')
  static const JournalDetailTypeEnum OPENING_BALANCE = _$journalDetailTypeEnum_OPENING_BALANCE;
  @BuiltValueEnumConst(wireName: r'REVERSAL')
  static const JournalDetailTypeEnum REVERSAL = _$journalDetailTypeEnum_REVERSAL;
  @BuiltValueEnumConst(wireName: r'ASSET_SALE')
  static const JournalDetailTypeEnum ASSET_SALE = _$journalDetailTypeEnum_ASSET_SALE;

  static Serializer<JournalDetailTypeEnum> get serializer => _$journalDetailTypeEnumSerializer;

  const JournalDetailTypeEnum._(String name): super(name);

  static BuiltSet<JournalDetailTypeEnum> get values => _$journalDetailTypeEnumValues;
  static JournalDetailTypeEnum valueOf(String name) => _$journalDetailTypeEnumValueOf(name);
}

