//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:simpul_api/src/model/member_card_category.dart';
import 'package:simpul_api/src/model/member_card_format.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'member_card_create.g.dart';

/// A missing codeFormat is QR.
///
/// Properties:
/// * [name] 
/// * [cardNumber] - Trimmed, then 1 to 64 characters. EAN13 needs 13 digits with a valid check digit; CODE39 takes A-Z, 0-9, space and - . $ / + %; QR and CODE128 take printable ASCII (BR-40).
/// * [codeFormat] 
/// * [category] 
/// * [color] - #RRGGBB; #14160F when absent.
/// * [note] 
@BuiltValue()
abstract class MemberCardCreate implements Built<MemberCardCreate, MemberCardCreateBuilder> {
  @BuiltValueField(wireName: r'name')
  String get name;

  /// Trimmed, then 1 to 64 characters. EAN13 needs 13 digits with a valid check digit; CODE39 takes A-Z, 0-9, space and - . $ / + %; QR and CODE128 take printable ASCII (BR-40).
  @BuiltValueField(wireName: r'cardNumber')
  String get cardNumber;

  @BuiltValueField(wireName: r'codeFormat')
  MemberCardFormat? get codeFormat;
  // enum codeFormatEnum {  QR,  CODE128,  EAN13,  CODE39,  };

  @BuiltValueField(wireName: r'category')
  MemberCardCategory? get category;
  // enum categoryEnum {  SHOPPING,  FOOD,  SPORT,  FUN,  TRAVEL,  OTHER,  };

  /// #RRGGBB; #14160F when absent.
  @BuiltValueField(wireName: r'color')
  String? get color;

  @BuiltValueField(wireName: r'note')
  String? get note;

  MemberCardCreate._();

  factory MemberCardCreate([void updates(MemberCardCreateBuilder b)]) = _$MemberCardCreate;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(MemberCardCreateBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<MemberCardCreate> get serializer => _$MemberCardCreateSerializer();
}

class _$MemberCardCreateSerializer implements PrimitiveSerializer<MemberCardCreate> {
  @override
  final Iterable<Type> types = const [MemberCardCreate, _$MemberCardCreate];

  @override
  final String wireName = r'MemberCardCreate';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    MemberCardCreate object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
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
  }

  @override
  Object serialize(
    Serializers serializers,
    MemberCardCreate object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required MemberCardCreateBuilder result,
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
        case r'cardNumber':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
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
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  MemberCardCreate deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = MemberCardCreateBuilder();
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


