//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:simpul_api/src/model/envelope_kind.dart';
import 'package:built_collection/built_collection.dart';
import 'package:simpul_api/src/model/budget_period.dart';
import 'package:simpul_api/src/model/goal_part.dart';
import 'package:simpul_api/src/model/date.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'envelope_update.g.dart';

/// Partial update; all fields except version are optional. budgetPeriod NONE removes the limit. targetMinor keeps the target date; 0 removes the target and its date. A kind other than SAVINGS removes the target.
///
/// Properties:
/// * [version] 
/// * [name] 
/// * [kind] 
/// * [icon] 
/// * [color] 
/// * [budgetPeriod] 
/// * [budgetLimitMinor] 
/// * [targetMinor] 
/// * [targetDate] 
/// * [targetParts] - Replaces every part; an empty list removes them (BR-53).
/// * [sortOrder] 
/// * [defaultCategoryId] - An EXPENSE category; null removes it, absent keeps it. Not on Free Funds (409 SYSTEM_ENVELOPE).
@BuiltValue()
abstract class EnvelopeUpdate implements Built<EnvelopeUpdate, EnvelopeUpdateBuilder> {
  @BuiltValueField(wireName: r'version')
  int get version;

  @BuiltValueField(wireName: r'name')
  String? get name;

  @BuiltValueField(wireName: r'kind')
  EnvelopeKind? get kind;
  // enum kindEnum {  NEEDS,  WANTS,  SAVINGS,  };

  @BuiltValueField(wireName: r'icon')
  String? get icon;

  @BuiltValueField(wireName: r'color')
  String? get color;

  @BuiltValueField(wireName: r'budgetPeriod')
  BudgetPeriod? get budgetPeriod;
  // enum budgetPeriodEnum {  NONE,  DAILY,  WEEKLY,  MONTHLY,  };

  @BuiltValueField(wireName: r'budgetLimitMinor')
  int? get budgetLimitMinor;

  @BuiltValueField(wireName: r'targetMinor')
  int? get targetMinor;

  @BuiltValueField(wireName: r'targetDate')
  Date? get targetDate;

  /// Replaces every part; an empty list removes them (BR-53).
  @BuiltValueField(wireName: r'targetParts')
  BuiltList<GoalPart>? get targetParts;

  @BuiltValueField(wireName: r'sortOrder')
  int? get sortOrder;

  /// An EXPENSE category; null removes it, absent keeps it. Not on Free Funds (409 SYSTEM_ENVELOPE).
  @BuiltValueField(wireName: r'defaultCategoryId')
  String? get defaultCategoryId;

  EnvelopeUpdate._();

  factory EnvelopeUpdate([void updates(EnvelopeUpdateBuilder b)]) = _$EnvelopeUpdate;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(EnvelopeUpdateBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<EnvelopeUpdate> get serializer => _$EnvelopeUpdateSerializer();
}

class _$EnvelopeUpdateSerializer implements PrimitiveSerializer<EnvelopeUpdate> {
  @override
  final Iterable<Type> types = const [EnvelopeUpdate, _$EnvelopeUpdate];

  @override
  final String wireName = r'EnvelopeUpdate';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    EnvelopeUpdate object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'version';
    yield serializers.serialize(
      object.version,
      specifiedType: const FullType(int),
    );
    if (object.name != null) {
      yield r'name';
      yield serializers.serialize(
        object.name,
        specifiedType: const FullType(String),
      );
    }
    if (object.kind != null) {
      yield r'kind';
      yield serializers.serialize(
        object.kind,
        specifiedType: const FullType(EnvelopeKind),
      );
    }
    if (object.icon != null) {
      yield r'icon';
      yield serializers.serialize(
        object.icon,
        specifiedType: const FullType(String),
      );
    }
    if (object.color != null) {
      yield r'color';
      yield serializers.serialize(
        object.color,
        specifiedType: const FullType(String),
      );
    }
    if (object.budgetPeriod != null) {
      yield r'budgetPeriod';
      yield serializers.serialize(
        object.budgetPeriod,
        specifiedType: const FullType(BudgetPeriod),
      );
    }
    if (object.budgetLimitMinor != null) {
      yield r'budgetLimitMinor';
      yield serializers.serialize(
        object.budgetLimitMinor,
        specifiedType: const FullType(int),
      );
    }
    if (object.targetMinor != null) {
      yield r'targetMinor';
      yield serializers.serialize(
        object.targetMinor,
        specifiedType: const FullType(int),
      );
    }
    if (object.targetDate != null) {
      yield r'targetDate';
      yield serializers.serialize(
        object.targetDate,
        specifiedType: const FullType(Date),
      );
    }
    if (object.targetParts != null) {
      yield r'targetParts';
      yield serializers.serialize(
        object.targetParts,
        specifiedType: const FullType(BuiltList, [FullType(GoalPart)]),
      );
    }
    if (object.sortOrder != null) {
      yield r'sortOrder';
      yield serializers.serialize(
        object.sortOrder,
        specifiedType: const FullType(int),
      );
    }
    if (object.defaultCategoryId != null) {
      yield r'defaultCategoryId';
      yield serializers.serialize(
        object.defaultCategoryId,
        specifiedType: const FullType.nullable(String),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    EnvelopeUpdate object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required EnvelopeUpdateBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'version':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.version = valueDes;
          break;
        case r'name':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.name = valueDes;
          break;
        case r'kind':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(EnvelopeKind),
          ) as EnvelopeKind?;
          if (valueDes == null) continue;
          result.kind = valueDes;
          break;
        case r'icon':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.icon = valueDes;
          break;
        case r'color':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.color = valueDes;
          break;
        case r'budgetPeriod':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(BudgetPeriod),
          ) as BudgetPeriod?;
          if (valueDes == null) continue;
          result.budgetPeriod = valueDes;
          break;
        case r'budgetLimitMinor':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(int),
          ) as int?;
          if (valueDes == null) continue;
          result.budgetLimitMinor = valueDes;
          break;
        case r'targetMinor':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(int),
          ) as int?;
          if (valueDes == null) continue;
          result.targetMinor = valueDes;
          break;
        case r'targetDate':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(Date),
          ) as Date?;
          if (valueDes == null) continue;
          result.targetDate = valueDes;
          break;
        case r'targetParts':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(BuiltList, [FullType(GoalPart)]),
          ) as BuiltList<GoalPart>?;
          if (valueDes == null) continue;
          result.targetParts.replace(valueDes);
          break;
        case r'sortOrder':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(int),
          ) as int?;
          if (valueDes == null) continue;
          result.sortOrder = valueDes;
          break;
        case r'defaultCategoryId':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.defaultCategoryId = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  EnvelopeUpdate deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = EnvelopeUpdateBuilder();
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


