//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:simpul_api/src/model/member_card_category.dart';
import 'package:simpul_api/src/model/member_card_format.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'member_card_update.g.dart';

/// Partial update; every field is optional.
///
/// Properties:
/// * [name] 
/// * [cardNumber] 
/// * [codeFormat] 
/// * [category] 
/// * [color] 
/// * [note] - Empty string clears the note.
/// * [isFavorite] 
/// * [sortOrder] 
@BuiltValue()
abstract class MemberCardUpdate implements Built<MemberCardUpdate, MemberCardUpdateBuilder> {
  @BuiltValueField(wireName: r'name')
  String? get name;

  @BuiltValueField(wireName: r'cardNumber')
  String? get cardNumber;

  @BuiltValueField(wireName: r'codeFormat')
  MemberCardFormat? get codeFormat;
  // enum codeFormatEnum {  QR,  CODE128,  EAN13,  CODE39,  };

  @BuiltValueField(wireName: r'category')
  MemberCardCategory? get category;
  // enum categoryEnum {  SHOPPING,  FOOD,  SPORT,  FUN,  TRAVEL,  OTHER,  };

  @BuiltValueField(wireName: r'color')
  String? get color;

  /// Empty string clears the note.
  @BuiltValueField(wireName: r'note')
  String? get note;

  @BuiltValueField(wireName: r'isFavorite')
  bool? get isFavorite;

  @BuiltValueField(wireName: r'sortOrder')
  int? get sortOrder;

  MemberCardUpdate._();

  factory MemberCardUpdate([void updates(MemberCardUpdateBuilder b)]) = _$MemberCardUpdate;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(MemberCardUpdateBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<MemberCardUpdate> get serializer => _$MemberCardUpdateSerializer();
}

class _$MemberCardUpdateSerializer implements PrimitiveSerializer<MemberCardUpdate> {
  @override
  final Iterable<Type> types = const [MemberCardUpdate, _$MemberCardUpdate];

  @override
  final String wireName = r'MemberCardUpdate';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    MemberCardUpdate object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.name != null) {
      yield r'name';
      yield serializers.serialize(
        object.name,
        specifiedType: const FullType(String),
      );
    }
    if (object.cardNumber != null) {
      yield r'cardNumber';
      yield serializers.serialize(
        object.cardNumber,
        specifiedType: const FullType(String),
      );
    }
    if (object.codeFormat != null) {
      yield r'codeFormat';
      yield serializers.serialize(
        object.codeFormat,
        specifiedType: const FullType(MemberCardFormat),
      );
    }
    if (object.category != null) {
      yield r'category';
      yield serializers.serialize(
        object.category,
        specifiedType: const FullType(MemberCardCategory),
      );
    }
    if (object.color != null) {
      yield r'color';
      yield serializers.serialize(
        object.color,
        specifiedType: const FullType(String),
      );
    }
    if (object.note != null) {
      yield r'note';
      yield serializers.serialize(
        object.note,
        specifiedType: const FullType(String),
      );
    }
    if (object.isFavorite != null) {
      yield r'isFavorite';
      yield serializers.serialize(
        object.isFavorite,
        specifiedType: const FullType(bool),
      );
    }
    if (object.sortOrder != null) {
      yield r'sortOrder';
      yield serializers.serialize(
        object.sortOrder,
        specifiedType: const FullType(int),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    MemberCardUpdate object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required MemberCardUpdateBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'name':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.name = valueDes;
          break;
        case r'cardNumber':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.cardNumber = valueDes;
          break;
        case r'codeFormat':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(MemberCardFormat),
          ) as MemberCardFormat?;
          if (valueDes == null) continue;
          result.codeFormat = valueDes;
          break;
        case r'category':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(MemberCardCategory),
          ) as MemberCardCategory?;
          if (valueDes == null) continue;
          result.category = valueDes;
          break;
        case r'color':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.color = valueDes;
          break;
        case r'note':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.note = valueDes;
          break;
        case r'isFavorite':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(bool),
          ) as bool?;
          if (valueDes == null) continue;
          result.isFavorite = valueDes;
          break;
        case r'sortOrder':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(int),
          ) as int?;
          if (valueDes == null) continue;
          result.sortOrder = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  MemberCardUpdate deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = MemberCardUpdateBuilder();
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


