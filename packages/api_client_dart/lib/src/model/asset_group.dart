//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:simpul_api/src/model/asset_class.dart';
import 'package:built_collection/built_collection.dart';
import 'package:simpul_api/src/model/asset.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'asset_group.g.dart';

/// AssetGroup
///
/// Properties:
/// * [assetClass] 
/// * [assets] 
@BuiltValue()
abstract class AssetGroup implements Built<AssetGroup, AssetGroupBuilder> {
  @BuiltValueField(wireName: r'assetClass')
  AssetClass get assetClass;
  // enum assetClassEnum {  STOCK,  CRYPTO,  MUTUAL_FUND,  GOLD,  DEPOSIT,  DEBT,  };

  @BuiltValueField(wireName: r'assets')
  BuiltList<Asset> get assets;

  AssetGroup._();

  factory AssetGroup([void updates(AssetGroupBuilder b)]) = _$AssetGroup;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(AssetGroupBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<AssetGroup> get serializer => _$AssetGroupSerializer();
}

class _$AssetGroupSerializer implements PrimitiveSerializer<AssetGroup> {
  @override
  final Iterable<Type> types = const [AssetGroup, _$AssetGroup];

  @override
  final String wireName = r'AssetGroup';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    AssetGroup object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'assetClass';
    yield serializers.serialize(
      object.assetClass,
      specifiedType: const FullType(AssetClass),
    );
    yield r'assets';
    yield serializers.serialize(
      object.assets,
      specifiedType: const FullType(BuiltList, [FullType(Asset)]),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    AssetGroup object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required AssetGroupBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'assetClass':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(AssetClass),
          ) as AssetClass;
          result.assetClass = valueDes;
          break;
        case r'assets':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(Asset)]),
          ) as BuiltList<Asset>;
          result.assets.replace(valueDes);
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  AssetGroup deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = AssetGroupBuilder();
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


