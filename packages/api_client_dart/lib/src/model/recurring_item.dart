//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:simpul_api/src/model/recurring_kind.dart';
import 'package:simpul_api/src/model/currency.dart';
import 'package:simpul_api/src/model/date.dart';
import 'package:simpul_api/src/model/recurring_cycle.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'recurring_item.g.dart';

/// RecurringItem
///
/// Properties:
/// * [id] 
/// * [kind] 
/// * [name] 
/// * [amountMinor] 
/// * [currency] 
/// * [accountId] 
/// * [envelopeId] 
/// * [categoryId] 
/// * [cycle] 
/// * [anchorDate] 
/// * [nextDueDate] 
/// * [daysUntilDue] - Days from today in the user's timezone to `nextDueDate`, negative when overdue; null when paused.
/// * [monthlyEquivalentMinor] - BR-34 in the base currency; null for an item in another currency.
/// * [isActive] 
/// * [note] 
/// * [lastSettledAt] 
/// * [createdAt] 
@BuiltValue()
abstract class RecurringItem implements Built<RecurringItem, RecurringItemBuilder> {
  @BuiltValueField(wireName: r'id')
  String get id;

  @BuiltValueField(wireName: r'kind')
  RecurringKind get kind;
  // enum kindEnum {  EXPENSE,  INCOME,  };

  @BuiltValueField(wireName: r'name')
  String get name;

  @BuiltValueField(wireName: r'amountMinor')
  int get amountMinor;

  @BuiltValueField(wireName: r'currency')
  Currency get currency;
  // enum currencyEnum {  IDR,  USD,  };

  @BuiltValueField(wireName: r'accountId')
  String get accountId;

  @BuiltValueField(wireName: r'envelopeId')
  String? get envelopeId;

  @BuiltValueField(wireName: r'categoryId')
  String? get categoryId;

  @BuiltValueField(wireName: r'cycle')
  RecurringCycle get cycle;
  // enum cycleEnum {  WEEKLY,  BIWEEKLY,  MONTHLY,  QUARTERLY,  YEARLY,  };

  @BuiltValueField(wireName: r'anchorDate')
  Date get anchorDate;

  @BuiltValueField(wireName: r'nextDueDate')
  Date get nextDueDate;

  /// Days from today in the user's timezone to `nextDueDate`, negative when overdue; null when paused.
  @BuiltValueField(wireName: r'daysUntilDue')
  int? get daysUntilDue;

  /// BR-34 in the base currency; null for an item in another currency.
  @BuiltValueField(wireName: r'monthlyEquivalentMinor')
  int? get monthlyEquivalentMinor;

  @BuiltValueField(wireName: r'isActive')
  bool get isActive;

  @BuiltValueField(wireName: r'note')
  String? get note;

  @BuiltValueField(wireName: r'lastSettledAt')
  DateTime? get lastSettledAt;

  @BuiltValueField(wireName: r'createdAt')
  DateTime get createdAt;

  RecurringItem._();

  factory RecurringItem([void updates(RecurringItemBuilder b)]) = _$RecurringItem;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(RecurringItemBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<RecurringItem> get serializer => _$RecurringItemSerializer();
}

class _$RecurringItemSerializer implements PrimitiveSerializer<RecurringItem> {
  @override
  final Iterable<Type> types = const [RecurringItem, _$RecurringItem];

  @override
  final String wireName = r'RecurringItem';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    RecurringItem object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'id';
    yield serializers.serialize(
      object.id,
      specifiedType: const FullType(String),
    );
    yield r'kind';
    yield serializers.serialize(
      object.kind,
      specifiedType: const FullType(RecurringKind),
    );
    yield r'name';
    yield serializers.serialize(
      object.name,
      specifiedType: const FullType(String),
    );
    yield r'amountMinor';
    yield serializers.serialize(
      object.amountMinor,
      specifiedType: const FullType(int),
    );
    yield r'currency';
    yield serializers.serialize(
      object.currency,
      specifiedType: const FullType(Currency),
    );
    yield r'accountId';
    yield serializers.serialize(
      object.accountId,
      specifiedType: const FullType(String),
    );
    yield r'envelopeId';
    yield object.envelopeId == null ? null : serializers.serialize(
      object.envelopeId,
      specifiedType: const FullType.nullable(String),
    );
    yield r'categoryId';
    yield object.categoryId == null ? null : serializers.serialize(
      object.categoryId,
      specifiedType: const FullType.nullable(String),
    );
    yield r'cycle';
    yield serializers.serialize(
      object.cycle,
      specifiedType: const FullType(RecurringCycle),
    );
    yield r'anchorDate';
    yield serializers.serialize(
      object.anchorDate,
      specifiedType: const FullType(Date),
    );
    yield r'nextDueDate';
    yield serializers.serialize(
      object.nextDueDate,
      specifiedType: const FullType(Date),
    );
    yield r'daysUntilDue';
    yield object.daysUntilDue == null ? null : serializers.serialize(
      object.daysUntilDue,
      specifiedType: const FullType.nullable(int),
    );
    yield r'monthlyEquivalentMinor';
    yield object.monthlyEquivalentMinor == null ? null : serializers.serialize(
      object.monthlyEquivalentMinor,
      specifiedType: const FullType.nullable(int),
    );
    yield r'isActive';
    yield serializers.serialize(
      object.isActive,
      specifiedType: const FullType(bool),
    );
    yield r'note';
    yield object.note == null ? null : serializers.serialize(
      object.note,
      specifiedType: const FullType.nullable(String),
    );
    yield r'lastSettledAt';
    yield object.lastSettledAt == null ? null : serializers.serialize(
      object.lastSettledAt,
      specifiedType: const FullType.nullable(DateTime),
    );
    yield r'createdAt';
    yield serializers.serialize(
      object.createdAt,
      specifiedType: const FullType(DateTime),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    RecurringItem object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required RecurringItemBuilder result,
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
        case r'kind':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(RecurringKind),
          ) as RecurringKind;
          result.kind = valueDes;
          break;
        case r'name':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.name = valueDes;
          break;
        case r'amountMinor':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.amountMinor = valueDes;
          break;
        case r'currency':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(Currency),
          ) as Currency;
          result.currency = valueDes;
          break;
        case r'accountId':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.accountId = valueDes;
          break;
        case r'envelopeId':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.envelopeId = valueDes;
          break;
        case r'categoryId':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.categoryId = valueDes;
          break;
        case r'cycle':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(RecurringCycle),
          ) as RecurringCycle;
          result.cycle = valueDes;
          break;
        case r'anchorDate':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(Date),
          ) as Date;
          result.anchorDate = valueDes;
          break;
        case r'nextDueDate':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(Date),
          ) as Date;
          result.nextDueDate = valueDes;
          break;
        case r'daysUntilDue':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(int),
          ) as int?;
          if (valueDes == null) continue;
          result.daysUntilDue = valueDes;
          break;
        case r'monthlyEquivalentMinor':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(int),
          ) as int?;
          if (valueDes == null) continue;
          result.monthlyEquivalentMinor = valueDes;
          break;
        case r'isActive':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(bool),
          ) as bool;
          result.isActive = valueDes;
          break;
        case r'note':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.note = valueDes;
          break;
        case r'lastSettledAt':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(DateTime),
          ) as DateTime?;
          if (valueDes == null) continue;
          result.lastSettledAt = valueDes;
          break;
        case r'createdAt':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(DateTime),
          ) as DateTime;
          result.createdAt = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  RecurringItem deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = RecurringItemBuilder();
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


