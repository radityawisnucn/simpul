//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:simpul_api/src/model/onboarding_ref.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'onboarding_result.g.dart';

/// OnboardingResult
///
/// Properties:
/// * [isOnboarded] 
/// * [accounts] 
/// * [envelopes] 
@BuiltValue()
abstract class OnboardingResult implements Built<OnboardingResult, OnboardingResultBuilder> {
  @BuiltValueField(wireName: r'isOnboarded')
  bool get isOnboarded;

  @BuiltValueField(wireName: r'accounts')
  BuiltList<OnboardingRef> get accounts;

  @BuiltValueField(wireName: r'envelopes')
  BuiltList<OnboardingRef> get envelopes;

  OnboardingResult._();

  factory OnboardingResult([void updates(OnboardingResultBuilder b)]) = _$OnboardingResult;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(OnboardingResultBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<OnboardingResult> get serializer => _$OnboardingResultSerializer();
}

class _$OnboardingResultSerializer implements PrimitiveSerializer<OnboardingResult> {
  @override
  final Iterable<Type> types = const [OnboardingResult, _$OnboardingResult];

  @override
  final String wireName = r'OnboardingResult';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    OnboardingResult object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'isOnboarded';
    yield serializers.serialize(
      object.isOnboarded,
      specifiedType: const FullType(bool),
    );
    yield r'accounts';
    yield serializers.serialize(
      object.accounts,
      specifiedType: const FullType(BuiltList, [FullType(OnboardingRef)]),
    );
    yield r'envelopes';
    yield serializers.serialize(
      object.envelopes,
      specifiedType: const FullType(BuiltList, [FullType(OnboardingRef)]),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    OnboardingResult object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required OnboardingResultBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'isOnboarded':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(bool),
          ) as bool;
          result.isOnboarded = valueDes;
          break;
        case r'accounts':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(OnboardingRef)]),
          ) as BuiltList<OnboardingRef>;
          result.accounts.replace(valueDes);
          break;
        case r'envelopes':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(OnboardingRef)]),
          ) as BuiltList<OnboardingRef>;
          result.envelopes.replace(valueDes);
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  OnboardingResult deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = OnboardingResultBuilder();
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


