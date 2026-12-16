//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:simpul_api/src/model/currency.dart';
import 'package:simpul_api/src/model/account_type.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'catalog_institution.g.dart';

/// CatalogInstitution
///
/// Properties:
/// * [code] - Lower-case [a-z0-9]+, the value of `institutionCode` on a Wallet.
/// * [name] 
/// * [type] 
/// * [currency] 
/// * [budgeted] - False for brokers and exchanges, which take no Budgets.
@BuiltValue()
abstract class CatalogInstitution implements Built<CatalogInstitution, CatalogInstitutionBuilder> {
  /// Lower-case [a-z0-9]+, the value of `institutionCode` on a Wallet.
  @BuiltValueField(wireName: r'code')
  String get code;

  @BuiltValueField(wireName: r'name')
  String get name;

  @BuiltValueField(wireName: r'type')
  AccountType get type;
  // enum typeEnum {  BANK,  EWALLET,  CASH,  };

  @BuiltValueField(wireName: r'currency')
  Currency get currency;
  // enum currencyEnum {  IDR,  USD,  };

  /// False for brokers and exchanges, which take no Budgets.
  @BuiltValueField(wireName: r'budgeted')
  bool get budgeted;

  CatalogInstitution._();

  factory CatalogInstitution([void updates(CatalogInstitutionBuilder b)]) = _$CatalogInstitution;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(CatalogInstitutionBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<CatalogInstitution> get serializer => _$CatalogInstitutionSerializer();
}

class _$CatalogInstitutionSerializer implements PrimitiveSerializer<CatalogInstitution> {
  @override
  final Iterable<Type> types = const [CatalogInstitution, _$CatalogInstitution];

  @override
  final String wireName = r'CatalogInstitution';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    CatalogInstitution object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'code';
    yield serializers.serialize(
      object.code,
      specifiedType: const FullType(String),
    );
    yield r'name';
    yield serializers.serialize(
      object.name,
      specifiedType: const FullType(String),
    );
    yield r'type';
    yield serializers.serialize(
      object.type,
      specifiedType: const FullType(AccountType),
    );
    yield r'currency';
    yield serializers.serialize(
      object.currency,
      specifiedType: const FullType(Currency),
    );
    yield r'budgeted';
    yield serializers.serialize(
      object.budgeted,
      specifiedType: const FullType(bool),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    CatalogInstitution object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required CatalogInstitutionBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'code':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.code = valueDes;
          break;
        case r'name':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.name = valueDes;
          break;
        case r'type':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(AccountType),
          ) as AccountType;
          result.type = valueDes;
          break;
        case r'currency':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(Currency),
          ) as Currency;
          result.currency = valueDes;
          break;
        case r'budgeted':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(bool),
          ) as bool;
          result.budgeted = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  CatalogInstitution deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = CatalogInstitutionBuilder();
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


