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

part 'onboarding_envelope.g.dart';

/// OnboardingEnvelope
///
/// Properties:
/// * [clientRef] 
/// * [name] 
/// * [kind] 
/// * [icon] 
/// * [categoryCode] - Code of the EXPENSE category its spending takes by default (BR-10); 400 UNKNOWN or WRONG_TYPE.
/// * [budgetPeriod] 
/// * [budgetLimitMinor] 
/// * [targetMinor] 
/// * [targetDate] 
/// * [targetParts] - The plan of a goal, in order (BR-53).
@BuiltValue()
abstract class OnboardingEnvelope implements Built<OnboardingEnvelope, OnboardingEnvelopeBuilder> {
  @BuiltValueField(wireName: r'clientRef')
  String get clientRef;

  @BuiltValueField(wireName: r'name')
  String get name;

  @BuiltValueField(wireName: r'kind')
  EnvelopeKind get kind;
  // enum kindEnum {  NEEDS,  WANTS,  SAVINGS,  };

  @BuiltValueField(wireName: r'icon')
  String? get icon;

  /// Code of the EXPENSE category its spending takes by default (BR-10); 400 UNKNOWN or WRONG_TYPE.
  @BuiltValueField(wireName: r'categoryCode')
  String? get categoryCode;

  @BuiltValueField(wireName: r'budgetPeriod')
  BudgetPeriod? get budgetPeriod;
  // enum budgetPeriodEnum {  NONE,  DAILY,  WEEKLY,  MONTHLY,  };

  @BuiltValueField(wireName: r'budgetLimitMinor')
  int? get budgetLimitMinor;

  @BuiltValueField(wireName: r'targetMinor')
  int? get targetMinor;

  @BuiltValueField(wireName: r'targetDate')
  Date? get targetDate;

  /// The plan of a goal, in order (BR-53).
  @BuiltValueField(wireName: r'targetParts')
  BuiltList<GoalPart>? get targetParts;

  OnboardingEnvelope._();

  factory OnboardingEnvelope([void updates(OnboardingEnvelopeBuilder b)]) = _$OnboardingEnvelope;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(OnboardingEnvelopeBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<OnboardingEnvelope> get serializer => _$OnboardingEnvelopeSerializer();
}

class _$OnboardingEnvelopeSerializer implements PrimitiveSerializer<OnboardingEnvelope> {
  @override
  final Iterable<Type> types = const [OnboardingEnvelope, _$OnboardingEnvelope];

  @override
  final String wireName = r'OnboardingEnvelope';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    OnboardingEnvelope object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'clientRef';
    yield serializers.serialize(
      object.clientRef,
      specifiedType: const FullType(String),
    );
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
    if (object.categoryCode != null) {
      yield r'categoryCode';
      yield serializers.serialize(
        object.categoryCode,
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
  }

  @override
  Object serialize(
    Serializers serializers,
    OnboardingEnvelope object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required OnboardingEnvelopeBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'clientRef':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.clientRef = valueDes;
          break;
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
        case r'categoryCode':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.categoryCode = valueDes;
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
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  OnboardingEnvelope deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = OnboardingEnvelopeBuilder();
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


