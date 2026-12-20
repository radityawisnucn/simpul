//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:simpul_api/src/model/member_card.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'member_card_list.g.dart';

/// MemberCardList
///
/// Properties:
/// * [items] 
@BuiltValue()
abstract class MemberCardList implements Built<MemberCardList, MemberCardListBuilder> {
  @BuiltValueField(wireName: r'items')
  BuiltList<MemberCard> get items;

  MemberCardList._();

  factory MemberCardList([void updates(MemberCardListBuilder b)]) = _$MemberCardList;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(MemberCardListBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<MemberCardList> get serializer => _$MemberCardListSerializer();
}

class _$MemberCardListSerializer implements PrimitiveSerializer<MemberCardList> {
  @override
  final Iterable<Type> types = const [MemberCardList, _$MemberCardList];

  @override
  final String wireName = r'MemberCardList';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    MemberCardList object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'items';
    yield serializers.serialize(
      object.items,
      specifiedType: const FullType(BuiltList, [FullType(MemberCard)]),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    MemberCardList object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required MemberCardListBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'items':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(MemberCard)]),
          ) as BuiltList<MemberCard>;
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
  MemberCardList deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = MemberCardListBuilder();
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


