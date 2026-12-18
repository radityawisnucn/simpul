//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:simpul_api/src/model/allocation_shortfall.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'allocation_shortfalls.g.dart';

/// AllocationShortfalls
///
/// Properties:
/// * [items] 
@BuiltValue()
abstract class AllocationShortfalls implements Built<AllocationShortfalls, AllocationShortfallsBuilder> {
  @BuiltValueField(wireName: r'items')
  BuiltList<AllocationShortfall> get items;

  AllocationShortfalls._();

  factory AllocationShortfalls([void updates(AllocationShortfallsBuilder b)]) = _$AllocationShortfalls;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(AllocationShortfallsBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<AllocationShortfalls> get serializer => _$AllocationShortfallsSerializer();
}

class _$AllocationShortfallsSerializer implements PrimitiveSerializer<AllocationShortfalls> {
  @override
  final Iterable<Type> types = const [AllocationShortfalls, _$AllocationShortfalls];

  @override
  final String wireName = r'AllocationShortfalls';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    AllocationShortfalls object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'items';
    yield serializers.serialize(
      object.items,
      specifiedType: const FullType(BuiltList, [FullType(AllocationShortfall)]),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    AllocationShortfalls object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required AllocationShortfallsBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'items':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(AllocationShortfall)]),
          ) as BuiltList<AllocationShortfall>;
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
  AllocationShortfalls deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = AllocationShortfallsBuilder();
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


