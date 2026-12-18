//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:simpul_api/src/model/catalog_institution.dart';
import 'package:built_collection/built_collection.dart';
import 'package:simpul_api/src/model/catalog_category.dart';
import 'package:simpul_api/src/model/currency.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'catalog.g.dart';

/// Catalog
///
/// Properties:
/// * [institutions] 
/// * [categories] - System categories, EXPENSE first, in display order (BR-10).
/// * [currencies] 
@BuiltValue()
abstract class Catalog implements Built<Catalog, CatalogBuilder> {
  @BuiltValueField(wireName: r'institutions')
  BuiltList<CatalogInstitution> get institutions;

  /// System categories, EXPENSE first, in display order (BR-10).
  @BuiltValueField(wireName: r'categories')
  BuiltList<CatalogCategory> get categories;

  @BuiltValueField(wireName: r'currencies')
  BuiltList<Currency> get currencies;

  Catalog._();

  factory Catalog([void updates(CatalogBuilder b)]) = _$Catalog;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(CatalogBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<Catalog> get serializer => _$CatalogSerializer();
}

class _$CatalogSerializer implements PrimitiveSerializer<Catalog> {
  @override
  final Iterable<Type> types = const [Catalog, _$Catalog];

  @override
  final String wireName = r'Catalog';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    Catalog object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'institutions';
    yield serializers.serialize(
      object.institutions,
      specifiedType: const FullType(BuiltList, [FullType(CatalogInstitution)]),
    );
    yield r'categories';
    yield serializers.serialize(
      object.categories,
      specifiedType: const FullType(BuiltList, [FullType(CatalogCategory)]),
    );
    yield r'currencies';
    yield serializers.serialize(
      object.currencies,
      specifiedType: const FullType(BuiltList, [FullType(Currency)]),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    Catalog object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required CatalogBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'institutions':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(CatalogInstitution)]),
          ) as BuiltList<CatalogInstitution>;
          result.institutions.replace(valueDes);
          break;
        case r'categories':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(CatalogCategory)]),
          ) as BuiltList<CatalogCategory>;
          result.categories.replace(valueDes);
          break;
        case r'currencies':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(Currency)]),
          ) as BuiltList<Currency>;
          result.currencies.replace(valueDes);
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  Catalog deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = CatalogBuilder();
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


