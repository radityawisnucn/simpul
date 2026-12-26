//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:simpul_api/src/model/member_card_category.dart';
import 'package:simpul_api/src/model/member_card_format.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'member_card.g.dart';

/// MemberCard
///
/// Properties:
/// * [id] 
/// * [name] 
/// * [cardNumber] - Plaintext, owner only. Never logged.
/// * [cardNumberLast4] - The last four characters (the whole number when shorter), for masked display.
/// * [codeFormat] 
/// * [category] 
/// * [color] - #RRGGBB
/// * [note] 
/// * [isFavorite] 
/// * [sortOrder] 
/// * [createdAt] 
/// * [updatedAt] 
@BuiltValue()
abstract class MemberCard implements Built<MemberCard, MemberCardBuilder> {
  @BuiltValueField(wireName: r'id')
  String get id;

  @BuiltValueField(wireName: r'name')
  String get name;

  /// Plaintext, owner only. Never logged.
  @BuiltValueField(wireName: r'cardNumber')
  String get cardNumber;

  /// The last four characters (the whole number when shorter), for masked display.
  @BuiltValueField(wireName: r'cardNumberLast4')
  String get cardNumberLast4;

  @BuiltValueField(wireName: r'codeFormat')
  MemberCardFormat get codeFormat;
  // enum codeFormatEnum {  QR,  CODE128,  EAN13,  CODE39,  };

  @BuiltValueField(wireName: r'category')
  MemberCardCategory get category;
  // enum categoryEnum {  SHOPPING,  FOOD,  SPORT,  FUN,  TRAVEL,  OTHER,  };

  /// #RRGGBB
  @BuiltValueField(wireName: r'color')
  String get color;

  @BuiltValueField(wireName: r'note')
  String? get note;

  @BuiltValueField(wireName: r'isFavorite')
  bool get isFavorite;

  @BuiltValueField(wireName: r'sortOrder')
  int get sortOrder;

  @BuiltValueField(wireName: r'createdAt')
  DateTime get createdAt;

  @BuiltValueField(wireName: r'updatedAt')
  DateTime get updatedAt;

  MemberCard._();

  factory MemberCard([void updates(MemberCardBuilder b)]) = _$MemberCard;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(MemberCardBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<MemberCard> get serializer => _$MemberCardSerializer();
}

class _$MemberCardSerializer implements PrimitiveSerializer<MemberCard> {
  @override
  final Iterable<Type> types = const [MemberCard, _$MemberCard];

  @override
  final String wireName = r'MemberCard';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    MemberCard object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'id';
    yield serializers.serialize(
      object.id,
      specifiedType: const FullType(String),
    );
    yield r'name';
    yield serializers.serialize(
      object.name,
      specifiedType: const FullType(String),
    );
    yield r'cardNumber';
    yield serializers.serialize(
      object.cardNumber,
      specifiedType: const FullType(String),
    );
    yield r'cardNumberLast4';
    yield serializers.serialize(
      object.cardNumberLast4,
      specifiedType: const FullType(String),
    );
    yield r'codeFormat';
    yield serializers.serialize(
      object.codeFormat,
      specifiedType: const FullType(MemberCardFormat),
    );
    yield r'category';
    yield serializers.serialize(
      object.category,
      specifiedType: const FullType(MemberCardCategory),
    );
    yield r'color';
    yield serializers.serialize(
      object.color,
      specifiedType: const FullType(String),
    );
    yield r'note';
    yield object.note == null ? null : serializers.serialize(
      object.note,
      specifiedType: const FullType.nullable(String),
    );
    yield r'isFavorite';
    yield serializers.serialize(
      object.isFavorite,
      specifiedType: const FullType(bool),
    );
    yield r'sortOrder';
    yield serializers.serialize(
      object.sortOrder,
      specifiedType: const FullType(int),
    );
    yield r'createdAt';
    yield serializers.serialize(
      object.createdAt,
      specifiedType: const FullType(DateTime),
    );
    yield r'updatedAt';
    yield serializers.serialize(
      object.updatedAt,
      specifiedType: const FullType(DateTime),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    MemberCard object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required MemberCardBuilder result,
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
            specifiedType: const FullType(String),
          ) as String;
          result.name = valueDes;
          break;
        case r'cardNumber':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.cardNumber = valueDes;
          break;
        case r'cardNumberLast4':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.cardNumberLast4 = valueDes;
          break;
        case r'codeFormat':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(MemberCardFormat),
          ) as MemberCardFormat;
          result.codeFormat = valueDes;
          break;
        case r'category':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(MemberCardCategory),
          ) as MemberCardCategory;
          result.category = valueDes;
          break;
        case r'color':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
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
            specifiedType: const FullType(bool),
          ) as bool;
          result.isFavorite = valueDes;
          break;
        case r'sortOrder':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.sortOrder = valueDes;
          break;
        case r'createdAt':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(DateTime),
          ) as DateTime;
          result.createdAt = valueDes;
          break;
        case r'updatedAt':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(DateTime),
          ) as DateTime;
          result.updatedAt = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  MemberCard deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = MemberCardBuilder();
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


