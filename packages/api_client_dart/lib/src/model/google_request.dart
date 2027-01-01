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
/// * [demoToken] - The access token of a demo user whose data comes along (BR-42). An account that is not set up yet becomes the demo itself; another one gets it as a Space, and the session is in that Space. 400 VALIDATION_FAILED when the demo is gone, 409 LIMIT_REACHED when there is no room for its Spaces; then nothing has changed. 
@BuiltValue()
abstract class GoogleRequest implements Built<GoogleRequest, GoogleRequestBuilder> {
  @BuiltValueField(wireName: r'idToken')
  String get idToken;

  /// The access token of a demo user whose data comes along (BR-42). An account that is not set up yet becomes the demo itself; another one gets it as a Space, and the session is in that Space. 400 VALIDATION_FAILED when the demo is gone, 409 LIMIT_REACHED when there is no room for its Spaces; then nothing has changed. 
  @BuiltValueField(wireName: r'demoToken')
  String? get demoToken;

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
    if (object.demoToken != null) {
      yield r'demoToken';
      yield serializers.serialize(
        object.demoToken,
        specifiedType: const FullType(String),
      );
    }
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
        case r'demoToken':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.demoToken = valueDes;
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


