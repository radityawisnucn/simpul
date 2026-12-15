//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'onboarding_ref.g.dart';

/// OnboardingRef
///
/// Properties:
/// * [clientRef] 
/// * [id] 
@BuiltValue()
abstract class OnboardingRef implements Built<OnboardingRef, OnboardingRefBuilder> {
  @BuiltValueField(wireName: r'clientRef')
  String get clientRef;

  @BuiltValueField(wireName: r'id')
  String get id;

  OnboardingRef._();

  factory OnboardingRef([void updates(OnboardingRefBuilder b)]) = _$OnboardingRef;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(OnboardingRefBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<OnboardingRef> get serializer => _$OnboardingRefSerializer();
}

class _$OnboardingRefSerializer implements PrimitiveSerializer<OnboardingRef> {
  @override
  final Iterable<Type> types = const [OnboardingRef, _$OnboardingRef];

  @override
  final String wireName = r'OnboardingRef';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    OnboardingRef object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'clientRef';
    yield serializers.serialize(
      object.clientRef,
      specifiedType: const FullType(String),
    );
    yield r'id';
    yield serializers.serialize(
      object.id,
      specifiedType: const FullType(String),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    OnboardingRef object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required OnboardingRefBuilder result,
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
        case r'id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.id = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  OnboardingRef deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = OnboardingRefBuilder();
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


