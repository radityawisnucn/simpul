//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:simpul_api/src/model/asset.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'asset_sale.g.dart';

/// AssetSale
///
/// Properties:
/// * [asset] 
/// * [journalId] 
/// * [accountBalanceMinor] 
@BuiltValue()
abstract class AssetSale implements Built<AssetSale, AssetSaleBuilder> {
  @BuiltValueField(wireName: r'asset')
  Asset get asset;

  @BuiltValueField(wireName: r'journalId')
  String get journalId;

  @BuiltValueField(wireName: r'accountBalanceMinor')
  int get accountBalanceMinor;

  AssetSale._();

  factory AssetSale([void updates(AssetSaleBuilder b)]) = _$AssetSale;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(AssetSaleBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<AssetSale> get serializer => _$AssetSaleSerializer();
}

class _$AssetSaleSerializer implements PrimitiveSerializer<AssetSale> {
  @override
  final Iterable<Type> types = const [AssetSale, _$AssetSale];

  @override
  final String wireName = r'AssetSale';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    AssetSale object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'asset';
    yield serializers.serialize(
      object.asset,
      specifiedType: const FullType(Asset),
    );
    yield r'journalId';
    yield serializers.serialize(
      object.journalId,
      specifiedType: const FullType(String),
    );
    yield r'accountBalanceMinor';
    yield serializers.serialize(
      object.accountBalanceMinor,
      specifiedType: const FullType(int),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    AssetSale object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required AssetSaleBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'asset':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(Asset),
          ) as Asset;
          result.asset.replace(valueDes);
          break;
        case r'journalId':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.journalId = valueDes;
          break;
        case r'accountBalanceMinor':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.accountBalanceMinor = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  AssetSale deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = AssetSaleBuilder();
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


