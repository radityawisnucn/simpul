//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'space_create.g.dart';

/// SpaceCreate
///
/// Properties:
/// * [name] 
@BuiltValue()
abstract class SpaceCreate implements Built<SpaceCreate, SpaceCreateBuilder> {
  @BuiltValueField(wireName: r'name')
  String get name;

  SpaceCreate._();

  factory SpaceCreate([void updates(SpaceCreateBuilder b)]) = _$SpaceCreate;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(SpaceCreateBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<SpaceCreate> get serializer => _$SpaceCreateSerializer();
}

class _$SpaceCreateSerializer implements PrimitiveSerializer<SpaceCreate> {
  @override
  final Iterable<Type> types = const [SpaceCreate, _$SpaceCreate];

  @override
  final String wireName = r'SpaceCreate';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    SpaceCreate object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'name';
    yield serializers.serialize(
      object.name,
      specifiedType: const FullType(String),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    SpaceCreate object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required SpaceCreateBuilder result,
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
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  SpaceCreate deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = SpaceCreateBuilder();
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


