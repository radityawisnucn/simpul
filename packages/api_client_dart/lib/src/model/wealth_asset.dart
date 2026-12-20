//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:simpul_api/src/model/asset_class.dart';
import 'package:simpul_api/src/model/currency.dart';
import 'package:simpul_api/src/model/money.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'wealth_asset.g.dart';

/// WealthAsset
///
/// Properties:
/// * [id] 
/// * [assetClass] 
/// * [name] 
/// * [symbol] 
/// * [quoteCurrency] 
/// * [value] - In the display currency.
/// * [unrealizedPnl] - In the display currency. Null for a debt and without avgBuyPrice.
/// * [unrealizedPnlPct] 
@BuiltValue()
abstract class WealthAsset implements Built<WealthAsset, WealthAssetBuilder> {
  @BuiltValueField(wireName: r'id')
  String get id;

  @BuiltValueField(wireName: r'assetClass')
  AssetClass get assetClass;
  // enum assetClassEnum {  STOCK,  CRYPTO,  MUTUAL_FUND,  GOLD,  DEPOSIT,  DEBT,  };

  @BuiltValueField(wireName: r'name')
  String get name;

  @BuiltValueField(wireName: r'symbol')
  String? get symbol;

  @BuiltValueField(wireName: r'quoteCurrency')
  Currency get quoteCurrency;
  // enum quoteCurrencyEnum {  IDR,  USD,  };

  /// In the display currency.
  @BuiltValueField(wireName: r'value')
  Money get value;

  /// In the display currency. Null for a debt and without avgBuyPrice.
  @BuiltValueField(wireName: r'unrealizedPnl')
  Money? get unrealizedPnl;

  @BuiltValueField(wireName: r'unrealizedPnlPct')
  String? get unrealizedPnlPct;

  WealthAsset._();

  factory WealthAsset([void updates(WealthAssetBuilder b)]) = _$WealthAsset;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(WealthAssetBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<WealthAsset> get serializer => _$WealthAssetSerializer();
}

class _$WealthAssetSerializer implements PrimitiveSerializer<WealthAsset> {
  @override
  final Iterable<Type> types = const [WealthAsset, _$WealthAsset];

  @override
  final String wireName = r'WealthAsset';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    WealthAsset object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'id';
    yield serializers.serialize(
      object.id,
      specifiedType: const FullType(String),
    );
    yield r'assetClass';
    yield serializers.serialize(
      object.assetClass,
      specifiedType: const FullType(AssetClass),
    );
    yield r'name';
    yield serializers.serialize(
      object.name,
      specifiedType: const FullType(String),
    );
    yield r'symbol';
    yield object.symbol == null ? null : serializers.serialize(
      object.symbol,
      specifiedType: const FullType.nullable(String),
    );
    yield r'quoteCurrency';
    yield serializers.serialize(
      object.quoteCurrency,
      specifiedType: const FullType(Currency),
    );
    yield r'value';
    yield serializers.serialize(
      object.value,
      specifiedType: const FullType(Money),
    );
    yield r'unrealizedPnl';
    yield object.unrealizedPnl == null ? null : serializers.serialize(
      object.unrealizedPnl,
      specifiedType: const FullType.nullable(Money),
    );
    yield r'unrealizedPnlPct';
    yield object.unrealizedPnlPct == null ? null : serializers.serialize(
      object.unrealizedPnlPct,
      specifiedType: const FullType.nullable(String),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    WealthAsset object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required WealthAssetBuilder result,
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
        case r'assetClass':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(AssetClass),
          ) as AssetClass;
          result.assetClass = valueDes;
          break;
        case r'name':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.name = valueDes;
          break;
        case r'symbol':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.symbol = valueDes;
          break;
        case r'quoteCurrency':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(Currency),
          ) as Currency;
          result.quoteCurrency = valueDes;
          break;
        case r'value':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(Money),
          ) as Money;
          result.value.replace(valueDes);
          break;
        case r'unrealizedPnl':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(Money),
          ) as Money?;
          if (valueDes == null) continue;
          result.unrealizedPnl.replace(valueDes);
          break;
        case r'unrealizedPnlPct':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.unrealizedPnlPct = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  WealthAsset deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = WealthAssetBuilder();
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


