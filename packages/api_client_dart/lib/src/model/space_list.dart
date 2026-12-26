//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:simpul_api/src/model/space.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'space_list.g.dart';

/// SpaceList
///
/// Properties:
/// * [items] 
@BuiltValue()
abstract class SpaceList implements Built<SpaceList, SpaceListBuilder> {
  @BuiltValueField(wireName: r'items')
  BuiltList<Space> get items;

  SpaceList._();

  factory SpaceList([void updates(SpaceListBuilder b)]) = _$SpaceList;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(SpaceListBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<SpaceList> get serializer => _$SpaceListSerializer();
}

class _$SpaceListSerializer implements PrimitiveSerializer<SpaceList> {
  @override
  final Iterable<Type> types = const [SpaceList, _$SpaceList];

  @override
  final String wireName = r'SpaceList';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    SpaceList object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'items';
    yield serializers.serialize(
      object.items,
      specifiedType: const FullType(BuiltList, [FullType(Space)]),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    SpaceList object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required SpaceListBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'items':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(Space)]),
          ) as BuiltList<Space>;
          result.items.replace(valueDes);
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  SpaceList deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = SpaceListBuilder();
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


