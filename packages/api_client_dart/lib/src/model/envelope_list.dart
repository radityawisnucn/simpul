//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:simpul_api/src/model/money.dart';
import 'package:simpul_api/src/model/envelope.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'envelope_list.g.dart';

/// EnvelopeList
///
/// Properties:
/// * [items] 
/// * [total] 
@BuiltValue()
abstract class EnvelopeList implements Built<EnvelopeList, EnvelopeListBuilder> {
  @BuiltValueField(wireName: r'items')
  BuiltList<Envelope> get items;

  @BuiltValueField(wireName: r'total')
  Money get total;

  EnvelopeList._();

  factory EnvelopeList([void updates(EnvelopeListBuilder b)]) = _$EnvelopeList;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(EnvelopeListBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<EnvelopeList> get serializer => _$EnvelopeListSerializer();
}

class _$EnvelopeListSerializer implements PrimitiveSerializer<EnvelopeList> {
  @override
  final Iterable<Type> types = const [EnvelopeList, _$EnvelopeList];

  @override
  final String wireName = r'EnvelopeList';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    EnvelopeList object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'items';
    yield serializers.serialize(
      object.items,
      specifiedType: const FullType(BuiltList, [FullType(Envelope)]),
    );
    yield r'total';
    yield serializers.serialize(
      object.total,
      specifiedType: const FullType(Money),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    EnvelopeList object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required EnvelopeListBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'items':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(Envelope)]),
          ) as BuiltList<Envelope>;
          result.items.replace(valueDes);
          break;
        case r'total':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(Money),
          ) as Money;
          result.total.replace(valueDes);
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  EnvelopeList deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = EnvelopeListBuilder();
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


