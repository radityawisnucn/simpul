//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:simpul_api/src/model/me.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'demo_session.g.dart';

/// DemoSession
///
/// Properties:
/// * [user] 
@BuiltValue()
abstract class DemoSession implements Built<DemoSession, DemoSessionBuilder> {
  @BuiltValueField(wireName: r'user')
  Me get user;

  DemoSession._();

  factory DemoSession([void updates(DemoSessionBuilder b)]) = _$DemoSession;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(DemoSessionBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<DemoSession> get serializer => _$DemoSessionSerializer();
}

class _$DemoSessionSerializer implements PrimitiveSerializer<DemoSession> {
  @override
  final Iterable<Type> types = const [DemoSession, _$DemoSession];

  @override
  final String wireName = r'DemoSession';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    DemoSession object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'user';
    yield serializers.serialize(
      object.user,
      specifiedType: const FullType(Me),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    DemoSession object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required DemoSessionBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'user':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(Me),
          ) as Me;
          result.user.replace(valueDes);
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  DemoSession deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = DemoSessionBuilder();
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


