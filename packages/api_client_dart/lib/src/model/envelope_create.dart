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

part 'envelope_create.g.dart';

/// EnvelopeCreate
///
/// Properties:
/// * [name] 
/// * [kind] 
/// * [icon] 
/// * [color] 
/// * [budgetPeriod] 
/// * [budgetLimitMinor] 
/// * [targetMinor] 
/// * [targetDate] 
/// * [targetParts] - Needs targetMinor; up to 20, together at most targetMinor (BR-53).
/// * [defaultCategoryId] - An EXPENSE category (400 WRONG_TYPE or UNKNOWN).
@BuiltValue()
abstract class EnvelopeCreate implements Built<EnvelopeCreate, EnvelopeCreateBuilder> {
  @BuiltValueField(wireName: r'name')
  String get name;

  @BuiltValueField(wireName: r'kind')
  EnvelopeKind get kind;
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

  /// Needs targetMinor; up to 20, together at most targetMinor (BR-53).
  @BuiltValueField(wireName: r'targetParts')
  BuiltList<GoalPart>? get targetParts;

  /// An EXPENSE category (400 WRONG_TYPE or UNKNOWN).
  @BuiltValueField(wireName: r'defaultCategoryId')
  String? get defaultCategoryId;

  EnvelopeCreate._();

  factory EnvelopeCreate([void updates(EnvelopeCreateBuilder b)]) = _$EnvelopeCreate;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(EnvelopeCreateBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<EnvelopeCreate> get serializer => _$EnvelopeCreateSerializer();
}

class _$EnvelopeCreateSerializer implements PrimitiveSerializer<EnvelopeCreate> {
  @override
  final Iterable<Type> types = const [EnvelopeCreate, _$EnvelopeCreate];

  @override
  final String wireName = r'EnvelopeCreate';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    EnvelopeCreate object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'name';
    yield serializers.serialize(
      object.name,
      specifiedType: const FullType(String),
    );
    yield r'kind';
    yield serializers.serialize(
      object.kind,
      specifiedType: const FullType(EnvelopeKind),
    );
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
    if (object.defaultCategoryId != null) {
      yield r'defaultCategoryId';
      yield serializers.serialize(
        object.defaultCategoryId,
        specifiedType: const FullType(String),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    EnvelopeCreate object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required EnvelopeCreateBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'name':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.name = valueDes;
          break;
        case r'kind':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(EnvelopeKind),
          ) as EnvelopeKind;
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
  EnvelopeCreate deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = EnvelopeCreateBuilder();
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


