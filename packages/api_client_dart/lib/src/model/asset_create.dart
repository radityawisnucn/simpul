//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:simpul_api/src/model/asset_class.dart';
import 'package:simpul_api/src/model/currency.dart';
import 'package:simpul_api/src/model/date.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'asset_create.g.dart';

/// AssetCreate
///
/// Properties:
/// * [assetClass] 
/// * [name] 
/// * [symbol] 
/// * [quantity] - Required except for DEPOSIT and DEBT, which take 1.
/// * [avgBuyPrice] 
/// * [currentPrice] 
/// * [followsMarket] - Only for a CRYPTO or GOLD `symbol` that `GET /market/price` knows (400 NOT_ALLOWED).
/// * [quoteCurrency] 
/// * [maturityDate] 
/// * [interestRatePct] 
/// * [note] 
@BuiltValue()
abstract class AssetCreate implements Built<AssetCreate, AssetCreateBuilder> {
  @BuiltValueField(wireName: r'assetClass')
  AssetClass get assetClass;
  // enum assetClassEnum {  STOCK,  CRYPTO,  MUTUAL_FUND,  GOLD,  DEPOSIT,  DEBT,  };

  @BuiltValueField(wireName: r'name')
  String get name;

  @BuiltValueField(wireName: r'symbol')
  String? get symbol;

  /// Required except for DEPOSIT and DEBT, which take 1.
  @BuiltValueField(wireName: r'quantity')
  String? get quantity;

  @BuiltValueField(wireName: r'avgBuyPrice')
  String? get avgBuyPrice;

  @BuiltValueField(wireName: r'currentPrice')
  String get currentPrice;

  /// Only for a CRYPTO or GOLD `symbol` that `GET /market/price` knows (400 NOT_ALLOWED).
  @BuiltValueField(wireName: r'followsMarket')
  bool? get followsMarket;

  @BuiltValueField(wireName: r'quoteCurrency')
  Currency get quoteCurrency;
  // enum quoteCurrencyEnum {  IDR,  USD,  };

  @BuiltValueField(wireName: r'maturityDate')
  Date? get maturityDate;

  @BuiltValueField(wireName: r'interestRatePct')
  String? get interestRatePct;

  @BuiltValueField(wireName: r'note')
  String? get note;

  AssetCreate._();

  factory AssetCreate([void updates(AssetCreateBuilder b)]) = _$AssetCreate;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(AssetCreateBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<AssetCreate> get serializer => _$AssetCreateSerializer();
}

class _$AssetCreateSerializer implements PrimitiveSerializer<AssetCreate> {
  @override
  final Iterable<Type> types = const [AssetCreate, _$AssetCreate];

  @override
  final String wireName = r'AssetCreate';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    AssetCreate object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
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
    if (object.symbol != null) {
      yield r'symbol';
      yield serializers.serialize(
        object.symbol,
        specifiedType: const FullType(String),
      );
    }
    if (object.quantity != null) {
      yield r'quantity';
      yield serializers.serialize(
        object.quantity,
        specifiedType: const FullType(String),
      );
    }
    if (object.avgBuyPrice != null) {
      yield r'avgBuyPrice';
      yield serializers.serialize(
        object.avgBuyPrice,
        specifiedType: const FullType(String),
      );
    }
    yield r'currentPrice';
    yield serializers.serialize(
      object.currentPrice,
      specifiedType: const FullType(String),
    );
    if (object.followsMarket != null) {
      yield r'followsMarket';
      yield serializers.serialize(
        object.followsMarket,
        specifiedType: const FullType(bool),
      );
    }
    yield r'quoteCurrency';
    yield serializers.serialize(
      object.quoteCurrency,
      specifiedType: const FullType(Currency),
    );
    if (object.maturityDate != null) {
      yield r'maturityDate';
      yield serializers.serialize(
        object.maturityDate,
        specifiedType: const FullType(Date),
      );
    }
    if (object.interestRatePct != null) {
      yield r'interestRatePct';
      yield serializers.serialize(
        object.interestRatePct,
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
    AssetCreate object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required AssetCreateBuilder result,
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
        case r'quantity':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.quantity = valueDes;
          break;
        case r'avgBuyPrice':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.avgBuyPrice = valueDes;
          break;
        case r'currentPrice':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.currentPrice = valueDes;
          break;
        case r'followsMarket':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(bool),
          ) as bool?;
          if (valueDes == null) continue;
          result.followsMarket = valueDes;
          break;
        case r'quoteCurrency':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(Currency),
          ) as Currency;
          result.quoteCurrency = valueDes;
          break;
        case r'maturityDate':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(Date),
          ) as Date?;
          if (valueDes == null) continue;
          result.maturityDate = valueDes;
          break;
        case r'interestRatePct':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.interestRatePct = valueDes;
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
  AssetCreate deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = AssetCreateBuilder();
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


