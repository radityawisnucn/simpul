//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'space.g.dart';

/// Space
///
/// Properties:
/// * [id] 
/// * [name] - Null for the main Space, the one that holds the login.
/// * [isOnboarded] 
/// * [isSample] - True for the Space with sample data, the only kind that can be removed.
@BuiltValue()
abstract class Space implements Built<Space, SpaceBuilder> {
  @BuiltValueField(wireName: r'id')
  String get id;

  /// Null for the main Space, the one that holds the login.
  @BuiltValueField(wireName: r'name')
  String? get name;

  @BuiltValueField(wireName: r'isOnboarded')
  bool get isOnboarded;

  /// True for the Space with sample data, the only kind that can be removed.
  @BuiltValueField(wireName: r'isSample')
  bool get isSample;

  Space._();

  factory Space([void updates(SpaceBuilder b)]) = _$Space;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(SpaceBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<Space> get serializer => _$SpaceSerializer();
}

class _$SpaceSerializer implements PrimitiveSerializer<Space> {
  @override
  final Iterable<Type> types = const [Space, _$Space];

  @override
  final String wireName = r'Space';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    Space object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'id';
    yield serializers.serialize(
      object.id,
      specifiedType: const FullType(String),
    );
    yield r'name';
    yield object.name == null ? null : serializers.serialize(
      object.name,
      specifiedType: const FullType.nullable(String),
    );
    yield r'isOnboarded';
    yield serializers.serialize(
      object.isOnboarded,
      specifiedType: const FullType(bool),
    );
    yield r'isSample';
    yield serializers.serialize(
      object.isSample,
      specifiedType: const FullType(bool),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    Space object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required SpaceBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.id = valueDes;
          break;
        case r'name':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.name = valueDes;
          break;
        case r'isOnboarded':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(bool),
          ) as bool;
          result.isOnboarded = valueDes;
          break;
        case r'isSample':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(bool),
          ) as bool;
          result.isSample = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  Space deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = SpaceBuilder();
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


