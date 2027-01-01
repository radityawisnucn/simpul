//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:simpul_api/src/model/journal_posting.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'journal_list_item.g.dart';

/// JournalListItem
///
/// Properties:
/// * [id] 
/// * [type] 
/// * [occurredAt] 
/// * [note] 
/// * [postings] 
/// * [reversedAt] - Set when the journal was voided.
/// * [reversalOf] - On a REVERSAL, the journal it mirrors.
/// * [originalAmountMinor] - On the newest journal of an amend chain, the amount of the first one (BR-07), positive.
/// * [originalCurrency] - Currency of `originalAmountMinor`; null with it.
/// * [runningBalanceMinor] - Balance of the `accountId` account (a Wallet with its Pockets) after this journal; null without `accountId`.
@BuiltValue()
abstract class JournalListItem implements Built<JournalListItem, JournalListItemBuilder> {
  @BuiltValueField(wireName: r'id')
  String get id;

  @BuiltValueField(wireName: r'type')
  JournalListItemTypeEnum get type;
  // enum typeEnum {  INCOME,  EXPENSE,  ENVELOPE_TRANSFER,  ALLOCATION,  ACCOUNT_TRANSFER,  FX_TRANSFER,  ADJUSTMENT,  OPENING_BALANCE,  REVERSAL,  ASSET_SALE,  };

  @BuiltValueField(wireName: r'occurredAt')
  DateTime get occurredAt;

  @BuiltValueField(wireName: r'note')
  String? get note;

  @BuiltValueField(wireName: r'postings')
  BuiltList<JournalPosting> get postings;

  /// Set when the journal was voided.
  @BuiltValueField(wireName: r'reversedAt')
  DateTime? get reversedAt;

  /// On a REVERSAL, the journal it mirrors.
  @BuiltValueField(wireName: r'reversalOf')
  String? get reversalOf;

  /// On the newest journal of an amend chain, the amount of the first one (BR-07), positive.
  @BuiltValueField(wireName: r'originalAmountMinor')
  int? get originalAmountMinor;

  /// Currency of `originalAmountMinor`; null with it.
  @BuiltValueField(wireName: r'originalCurrency')
  String? get originalCurrency;

  /// Balance of the `accountId` account (a Wallet with its Pockets) after this journal; null without `accountId`.
  @BuiltValueField(wireName: r'runningBalanceMinor')
  int? get runningBalanceMinor;

  JournalListItem._();

  factory JournalListItem([void updates(JournalListItemBuilder b)]) = _$JournalListItem;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(JournalListItemBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<JournalListItem> get serializer => _$JournalListItemSerializer();
}

class _$JournalListItemSerializer implements PrimitiveSerializer<JournalListItem> {
  @override
  final Iterable<Type> types = const [JournalListItem, _$JournalListItem];

  @override
  final String wireName = r'JournalListItem';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    JournalListItem object, {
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
      specifiedType: const FullType(JournalListItemTypeEnum),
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
    yield r'postings';
    yield serializers.serialize(
      object.postings,
      specifiedType: const FullType(BuiltList, [FullType(JournalPosting)]),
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
    yield r'originalAmountMinor';
    yield object.originalAmountMinor == null ? null : serializers.serialize(
      object.originalAmountMinor,
      specifiedType: const FullType.nullable(int),
    );
    yield r'originalCurrency';
    yield object.originalCurrency == null ? null : serializers.serialize(
      object.originalCurrency,
      specifiedType: const FullType.nullable(String),
    );
    yield r'runningBalanceMinor';
    yield object.runningBalanceMinor == null ? null : serializers.serialize(
      object.runningBalanceMinor,
      specifiedType: const FullType.nullable(int),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    JournalListItem object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required JournalListItemBuilder result,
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
            specifiedType: const FullType(JournalListItemTypeEnum),
          ) as JournalListItemTypeEnum;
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
        case r'postings':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(JournalPosting)]),
          ) as BuiltList<JournalPosting>;
          result.postings.replace(valueDes);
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
        case r'originalAmountMinor':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(int),
          ) as int?;
          if (valueDes == null) continue;
          result.originalAmountMinor = valueDes;
          break;
        case r'originalCurrency':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.originalCurrency = valueDes;
          break;
        case r'runningBalanceMinor':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(int),
          ) as int?;
          if (valueDes == null) continue;
          result.runningBalanceMinor = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  JournalListItem deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = JournalListItemBuilder();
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


class JournalListItemTypeEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'INCOME')
  static const JournalListItemTypeEnum INCOME = _$journalListItemTypeEnum_INCOME;
  @BuiltValueEnumConst(wireName: r'EXPENSE')
  static const JournalListItemTypeEnum EXPENSE = _$journalListItemTypeEnum_EXPENSE;
  @BuiltValueEnumConst(wireName: r'ENVELOPE_TRANSFER')
  static const JournalListItemTypeEnum ENVELOPE_TRANSFER = _$journalListItemTypeEnum_ENVELOPE_TRANSFER;
  @BuiltValueEnumConst(wireName: r'ALLOCATION')
  static const JournalListItemTypeEnum ALLOCATION = _$journalListItemTypeEnum_ALLOCATION;
  @BuiltValueEnumConst(wireName: r'ACCOUNT_TRANSFER')
  static const JournalListItemTypeEnum ACCOUNT_TRANSFER = _$journalListItemTypeEnum_ACCOUNT_TRANSFER;
  @BuiltValueEnumConst(wireName: r'FX_TRANSFER')
  static const JournalListItemTypeEnum FX_TRANSFER = _$journalListItemTypeEnum_FX_TRANSFER;
  @BuiltValueEnumConst(wireName: r'ADJUSTMENT')
  static const JournalListItemTypeEnum ADJUSTMENT = _$journalListItemTypeEnum_ADJUSTMENT;
  @BuiltValueEnumConst(wireName: r'OPENING_BALANCE')
  static const JournalListItemTypeEnum OPENING_BALANCE = _$journalListItemTypeEnum_OPENING_BALANCE;
  @BuiltValueEnumConst(wireName: r'REVERSAL')
  static const JournalListItemTypeEnum REVERSAL = _$journalListItemTypeEnum_REVERSAL;
  @BuiltValueEnumConst(wireName: r'ASSET_SALE')
  static const JournalListItemTypeEnum ASSET_SALE = _$journalListItemTypeEnum_ASSET_SALE;

  static Serializer<JournalListItemTypeEnum> get serializer => _$journalListItemTypeEnumSerializer;

  const JournalListItemTypeEnum._(String name): super(name);

  static BuiltSet<JournalListItemTypeEnum> get values => _$journalListItemTypeEnumValues;
  static JournalListItemTypeEnum valueOf(String name) => _$journalListItemTypeEnumValueOf(name);
}

