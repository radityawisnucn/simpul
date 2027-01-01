//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'space_switch_request.g.dart';

/// SpaceSwitchRequest
///
/// Properties:
/// * [spaceId] 
/// * [refreshToken] - Android only. Web sends the cookie instead.
@BuiltValue()
abstract class SpaceSwitchRequest implements Built<SpaceSwitchRequest, SpaceSwitchRequestBuilder> {
  @BuiltValueField(wireName: r'spaceId')
  String get spaceId;

  /// Android only. Web sends the cookie instead.
  @BuiltValueField(wireName: r'refreshToken')
  String? get refreshToken;

  SpaceSwitchRequest._();

  factory SpaceSwitchRequest([void updates(SpaceSwitchRequestBuilder b)]) = _$SpaceSwitchRequest;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(SpaceSwitchRequestBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<SpaceSwitchRequest> get serializer => _$SpaceSwitchRequestSerializer();
}

class _$SpaceSwitchRequestSerializer implements PrimitiveSerializer<SpaceSwitchRequest> {
  @override
  final Iterable<Type> types = const [SpaceSwitchRequest, _$SpaceSwitchRequest];

  @override
  final String wireName = r'SpaceSwitchRequest';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    SpaceSwitchRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'spaceId';
    yield serializers.serialize(
      object.spaceId,
      specifiedType: const FullType(String),
    );
    if (object.refreshToken != null) {
      yield r'refreshToken';
      yield serializers.serialize(
        object.refreshToken,
        specifiedType: const FullType(String),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    SpaceSwitchRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required SpaceSwitchRequestBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'spaceId':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.spaceId = valueDes;
          break;
        case r'refreshToken':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.refreshToken = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  SpaceSwitchRequest deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = SpaceSwitchRequestBuilder();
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


