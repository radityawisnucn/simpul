//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'catalog_category.g.dart';

/// CatalogCategory
///
/// Properties:
/// * [id] 
/// * [code] - Stable code; clients localize the name by it. A part is named after its whole, `food_drinks.coffee_snacks`.
/// * [parent] - Code of the category this one is part of (ADR-0073); null for a whole one.
/// * [type] 
/// * [icon] 
@BuiltValue()
abstract class CatalogCategory implements Built<CatalogCategory, CatalogCategoryBuilder> {
  @BuiltValueField(wireName: r'id')
  String get id;

  /// Stable code; clients localize the name by it. A part is named after its whole, `food_drinks.coffee_snacks`.
  @BuiltValueField(wireName: r'code')
  String get code;

  /// Code of the category this one is part of (ADR-0073); null for a whole one.
  @BuiltValueField(wireName: r'parent')
  String? get parent;

  @BuiltValueField(wireName: r'type')
  CatalogCategoryTypeEnum get type;
  // enum typeEnum {  INCOME,  EXPENSE,  };

  @BuiltValueField(wireName: r'icon')
  String get icon;

  CatalogCategory._();

  factory CatalogCategory([void updates(CatalogCategoryBuilder b)]) = _$CatalogCategory;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(CatalogCategoryBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<CatalogCategory> get serializer => _$CatalogCategorySerializer();
}

class _$CatalogCategorySerializer implements PrimitiveSerializer<CatalogCategory> {
  @override
  final Iterable<Type> types = const [CatalogCategory, _$CatalogCategory];

  @override
  final String wireName = r'CatalogCategory';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    CatalogCategory object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'id';
    yield serializers.serialize(
      object.id,
      specifiedType: const FullType(String),
    );
    yield r'code';
    yield serializers.serialize(
      object.code,
      specifiedType: const FullType(String),
    );
    yield r'parent';
    yield object.parent == null ? null : serializers.serialize(
      object.parent,
      specifiedType: const FullType.nullable(String),
    );
    yield r'type';
    yield serializers.serialize(
      object.type,
      specifiedType: const FullType(CatalogCategoryTypeEnum),
    );
    yield r'icon';
    yield serializers.serialize(
      object.icon,
      specifiedType: const FullType(String),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    CatalogCategory object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required CatalogCategoryBuilder result,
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
        case r'code':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.code = valueDes;
          break;
        case r'parent':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.parent = valueDes;
          break;
        case r'type':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(CatalogCategoryTypeEnum),
          ) as CatalogCategoryTypeEnum;
          result.type = valueDes;
          break;
        case r'icon':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.icon = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  CatalogCategory deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = CatalogCategoryBuilder();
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


class CatalogCategoryTypeEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'INCOME')
  static const CatalogCategoryTypeEnum INCOME = _$catalogCategoryTypeEnum_INCOME;
  @BuiltValueEnumConst(wireName: r'EXPENSE')
  static const CatalogCategoryTypeEnum EXPENSE = _$catalogCategoryTypeEnum_EXPENSE;

  static Serializer<CatalogCategoryTypeEnum> get serializer => _$catalogCategoryTypeEnumSerializer;

  const CatalogCategoryTypeEnum._(String name): super(name);

  static BuiltSet<CatalogCategoryTypeEnum> get values => _$catalogCategoryTypeEnumValues;
  static CatalogCategoryTypeEnum valueOf(String name) => _$catalogCategoryTypeEnumValueOf(name);
}

