//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'onboarding_allocation.g.dart';

/// OnboardingAllocation
///
/// Properties:
/// * [accountRef] 
/// * [envelopeRef] 
/// * [amountMinor] 
@BuiltValue()
abstract class OnboardingAllocation implements Built<OnboardingAllocation, OnboardingAllocationBuilder> {
  @BuiltValueField(wireName: r'accountRef')
  String get accountRef;

  @BuiltValueField(wireName: r'envelopeRef')
  String get envelopeRef;

  @BuiltValueField(wireName: r'amountMinor')
  int get amountMinor;

  OnboardingAllocation._();

  factory OnboardingAllocation([void updates(OnboardingAllocationBuilder b)]) = _$OnboardingAllocation;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(OnboardingAllocationBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<OnboardingAllocation> get serializer => _$OnboardingAllocationSerializer();
}

class _$OnboardingAllocationSerializer implements PrimitiveSerializer<OnboardingAllocation> {
  @override
  final Iterable<Type> types = const [OnboardingAllocation, _$OnboardingAllocation];

  @override
  final String wireName = r'OnboardingAllocation';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    OnboardingAllocation object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'accountRef';
    yield serializers.serialize(
      object.accountRef,
      specifiedType: const FullType(String),
    );
    yield r'envelopeRef';
    yield serializers.serialize(
      object.envelopeRef,
      specifiedType: const FullType(String),
    );
    yield r'amountMinor';
    yield serializers.serialize(
      object.amountMinor,
      specifiedType: const FullType(int),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    OnboardingAllocation object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required OnboardingAllocationBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'accountRef':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.accountRef = valueDes;
          break;
        case r'envelopeRef':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.envelopeRef = valueDes;
          break;
        case r'amountMinor':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.amountMinor = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  OnboardingAllocation deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = OnboardingAllocationBuilder();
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


