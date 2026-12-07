//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'google_request.g.dart';

/// GoogleRequest
///
/// Properties:
/// * [idToken] 
@BuiltValue()
abstract class GoogleRequest implements Built<GoogleRequest, GoogleRequestBuilder> {
  @BuiltValueField(wireName: r'idToken')
  String get idToken;

  GoogleRequest._();

  factory GoogleRequest([void updates(GoogleRequestBuilder b)]) = _$GoogleRequest;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(GoogleRequestBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<GoogleRequest> get serializer => _$GoogleRequestSerializer();
}

class _$GoogleRequestSerializer implements PrimitiveSerializer<GoogleRequest> {
  @override
  final Iterable<Type> types = const [GoogleRequest, _$GoogleRequest];

  @override
  final String wireName = r'GoogleRequest';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    GoogleRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'idToken';
    yield serializers.serialize(
      object.idToken,
      specifiedType: const FullType(String),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    GoogleRequest object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required GoogleRequestBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'idToken':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.idToken = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  GoogleRequest deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = GoogleRequestBuilder();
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


