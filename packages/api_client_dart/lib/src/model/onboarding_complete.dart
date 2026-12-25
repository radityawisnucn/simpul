//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:simpul_api/src/model/onboarding_profile.dart';
import 'package:simpul_api/src/model/onboarding_allocation.dart';
import 'package:simpul_api/src/model/onboarding_recurring_item.dart';
import 'package:built_collection/built_collection.dart';
import 'package:simpul_api/src/model/onboarding_account.dart';
import 'package:simpul_api/src/model/onboarding_envelope.dart';
import 'package:built_value/json_object.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'onboarding_complete.g.dart';

/// OnboardingComplete
///
/// Properties:
/// * [profile] 
/// * [accounts] - 1 to 40 entries, Pockets included (BR-41; 20 for demo users). Over the limit is 409 LIMIT_REACHED.
/// * [envelopes] - Up to 30 Budgets (15 for demo users). Over the limit is 409 LIMIT_REACHED.
/// * [allocations] 
/// * [assets] - Must be empty for now.
/// * [recurringItems] - The Bills with a due day; each becomes a monthly expense item (BR-41).
@BuiltValue()
abstract class OnboardingComplete implements Built<OnboardingComplete, OnboardingCompleteBuilder> {
  @BuiltValueField(wireName: r'profile')
  OnboardingProfile get profile;

  /// 1 to 40 entries, Pockets included (BR-41; 20 for demo users). Over the limit is 409 LIMIT_REACHED.
  @BuiltValueField(wireName: r'accounts')
  BuiltList<OnboardingAccount> get accounts;

  /// Up to 30 Budgets (15 for demo users). Over the limit is 409 LIMIT_REACHED.
  @BuiltValueField(wireName: r'envelopes')
  BuiltList<OnboardingEnvelope> get envelopes;

  @BuiltValueField(wireName: r'allocations')
  BuiltList<OnboardingAllocation> get allocations;

  /// Must be empty for now.
  @BuiltValueField(wireName: r'assets')
  BuiltList<JsonObject>? get assets;

  /// The Bills with a due day; each becomes a monthly expense item (BR-41).
  @BuiltValueField(wireName: r'recurringItems')
  BuiltList<OnboardingRecurringItem>? get recurringItems;

  OnboardingComplete._();

  factory OnboardingComplete([void updates(OnboardingCompleteBuilder b)]) = _$OnboardingComplete;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(OnboardingCompleteBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<OnboardingComplete> get serializer => _$OnboardingCompleteSerializer();
}

class _$OnboardingCompleteSerializer implements PrimitiveSerializer<OnboardingComplete> {
  @override
  final Iterable<Type> types = const [OnboardingComplete, _$OnboardingComplete];

  @override
  final String wireName = r'OnboardingComplete';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    OnboardingComplete object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'profile';
    yield serializers.serialize(
      object.profile,
      specifiedType: const FullType(OnboardingProfile),
    );
    yield r'accounts';
    yield serializers.serialize(
      object.accounts,
      specifiedType: const FullType(BuiltList, [FullType(OnboardingAccount)]),
    );
    yield r'envelopes';
    yield serializers.serialize(
      object.envelopes,
      specifiedType: const FullType(BuiltList, [FullType(OnboardingEnvelope)]),
    );
    yield r'allocations';
    yield serializers.serialize(
      object.allocations,
      specifiedType: const FullType(BuiltList, [FullType(OnboardingAllocation)]),
    );
    if (object.assets != null) {
      yield r'assets';
      yield serializers.serialize(
        object.assets,
        specifiedType: const FullType(BuiltList, [FullType(JsonObject)]),
      );
    }
    if (object.recurringItems != null) {
      yield r'recurringItems';
      yield serializers.serialize(
        object.recurringItems,
        specifiedType: const FullType(BuiltList, [FullType(OnboardingRecurringItem)]),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    OnboardingComplete object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required OnboardingCompleteBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'profile':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(OnboardingProfile),
          ) as OnboardingProfile;
          result.profile.replace(valueDes);
          break;
        case r'accounts':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(OnboardingAccount)]),
          ) as BuiltList<OnboardingAccount>;
          result.accounts.replace(valueDes);
          break;
        case r'envelopes':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(OnboardingEnvelope)]),
          ) as BuiltList<OnboardingEnvelope>;
          result.envelopes.replace(valueDes);
          break;
        case r'allocations':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(OnboardingAllocation)]),
          ) as BuiltList<OnboardingAllocation>;
          result.allocations.replace(valueDes);
          break;
        case r'assets':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(BuiltList, [FullType(JsonObject)]),
          ) as BuiltList<JsonObject>?;
          if (valueDes == null) continue;
          result.assets.replace(valueDes);
          break;
        case r'recurringItems':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(BuiltList, [FullType(OnboardingRecurringItem)]),
          ) as BuiltList<OnboardingRecurringItem>?;
          if (valueDes == null) continue;
          result.recurringItems.replace(valueDes);
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  OnboardingComplete deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = OnboardingCompleteBuilder();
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


