//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:simpul_api/src/model/asset_class.dart';
import 'package:simpul_api/src/model/currency.dart';
import 'package:simpul_api/src/model/money.dart';
import 'package:simpul_api/src/model/date.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'asset.g.dart';

/// Asset
///
/// Properties:
/// * [followsMarket] - The server keeps `currentPrice` up to date (ADR-0073).
/// * [id] 
/// * [assetClass] 
/// * [name] 
/// * [symbol] 
/// * [quantity] - Decimal string. Stocks are in shares (1 lot = 100 shares, shown in the UI only).
/// * [avgBuyPrice] - Price per unit in the quote currency; null when unknown, which makes cost and PnL null.
/// * [currentPrice] - Price per unit in the quote currency, entered by hand, or the market's with `followsMarket` (FR-WLT-06).
/// * [quoteCurrency] 
/// * [maturityDate] 
/// * [interestRatePct] - Percent per year, information only.
/// * [note] 
/// * [priceUpdatedAt] 
/// * [isArchived] 
/// * [version] 
/// * [createdAt] 
/// * [value] - round_half_even(quantity x currentPrice x 10^e) in the quote currency (BR-30).
/// * [cost] - The same with avgBuyPrice. Null without it.
/// * [unrealizedPnl] - value minus cost, in the quote currency. Null without avgBuyPrice.
/// * [unrealizedPnlPct] - PnL / cost in percent with one decimal (\"12.8\"). Null without avgBuyPrice or when cost is 0.
@BuiltValue()
abstract class Asset implements Built<Asset, AssetBuilder> {
  /// The server keeps `currentPrice` up to date (ADR-0073).
  @BuiltValueField(wireName: r'followsMarket')
  bool get followsMarket;

  @BuiltValueField(wireName: r'id')
  String get id;

  @BuiltValueField(wireName: r'assetClass')
  AssetClass get assetClass;
  // enum assetClassEnum {  STOCK,  CRYPTO,  MUTUAL_FUND,  GOLD,  DEPOSIT,  DEBT,  };

  @BuiltValueField(wireName: r'name')
  String get name;

  @BuiltValueField(wireName: r'symbol')
  String? get symbol;

  /// Decimal string. Stocks are in shares (1 lot = 100 shares, shown in the UI only).
  @BuiltValueField(wireName: r'quantity')
  String get quantity;

  /// Price per unit in the quote currency; null when unknown, which makes cost and PnL null.
  @BuiltValueField(wireName: r'avgBuyPrice')
  String? get avgBuyPrice;

  /// Price per unit in the quote currency, entered by hand, or the market's with `followsMarket` (FR-WLT-06).
  @BuiltValueField(wireName: r'currentPrice')
  String get currentPrice;

  @BuiltValueField(wireName: r'quoteCurrency')
  Currency get quoteCurrency;
  // enum quoteCurrencyEnum {  IDR,  USD,  };

  @BuiltValueField(wireName: r'maturityDate')
  Date? get maturityDate;

  /// Percent per year, information only.
  @BuiltValueField(wireName: r'interestRatePct')
  String? get interestRatePct;

  @BuiltValueField(wireName: r'note')
  String? get note;

  @BuiltValueField(wireName: r'priceUpdatedAt')
  DateTime get priceUpdatedAt;

  @BuiltValueField(wireName: r'isArchived')
  bool get isArchived;

  @BuiltValueField(wireName: r'version')
  int get version;

  @BuiltValueField(wireName: r'createdAt')
  DateTime get createdAt;

  /// round_half_even(quantity x currentPrice x 10^e) in the quote currency (BR-30).
  @BuiltValueField(wireName: r'value')
  Money get value;

  /// The same with avgBuyPrice. Null without it.
  @BuiltValueField(wireName: r'cost')
  Money? get cost;

  /// value minus cost, in the quote currency. Null without avgBuyPrice.
  @BuiltValueField(wireName: r'unrealizedPnl')
  Money? get unrealizedPnl;

  /// PnL / cost in percent with one decimal (\"12.8\"). Null without avgBuyPrice or when cost is 0.
  @BuiltValueField(wireName: r'unrealizedPnlPct')
  String? get unrealizedPnlPct;

  Asset._();

  factory Asset([void updates(AssetBuilder b)]) = _$Asset;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(AssetBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<Asset> get serializer => _$AssetSerializer();
}

class _$AssetSerializer implements PrimitiveSerializer<Asset> {
  @override
  final Iterable<Type> types = const [Asset, _$Asset];

  @override
  final String wireName = r'Asset';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    Asset object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'followsMarket';
    yield serializers.serialize(
      object.followsMarket,
      specifiedType: const FullType(bool),
    );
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
    yield r'quantity';
    yield serializers.serialize(
      object.quantity,
      specifiedType: const FullType(String),
    );
    yield r'avgBuyPrice';
    yield object.avgBuyPrice == null ? null : serializers.serialize(
      object.avgBuyPrice,
      specifiedType: const FullType.nullable(String),
    );
    yield r'currentPrice';
    yield serializers.serialize(
      object.currentPrice,
      specifiedType: const FullType(String),
    );
    yield r'quoteCurrency';
    yield serializers.serialize(
      object.quoteCurrency,
      specifiedType: const FullType(Currency),
    );
    yield r'maturityDate';
    yield object.maturityDate == null ? null : serializers.serialize(
      object.maturityDate,
      specifiedType: const FullType.nullable(Date),
    );
    yield r'interestRatePct';
    yield object.interestRatePct == null ? null : serializers.serialize(
      object.interestRatePct,
      specifiedType: const FullType.nullable(String),
    );
    yield r'note';
    yield object.note == null ? null : serializers.serialize(
      object.note,
      specifiedType: const FullType.nullable(String),
    );
    yield r'priceUpdatedAt';
    yield serializers.serialize(
      object.priceUpdatedAt,
      specifiedType: const FullType(DateTime),
    );
    yield r'isArchived';
    yield serializers.serialize(
      object.isArchived,
      specifiedType: const FullType(bool),
    );
    yield r'version';
    yield serializers.serialize(
      object.version,
      specifiedType: const FullType(int),
    );
    yield r'createdAt';
    yield serializers.serialize(
      object.createdAt,
      specifiedType: const FullType(DateTime),
    );
    yield r'value';
    yield serializers.serialize(
      object.value,
      specifiedType: const FullType(Money),
    );
    yield r'cost';
    yield object.cost == null ? null : serializers.serialize(
      object.cost,
      specifiedType: const FullType.nullable(Money),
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
    Asset object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required AssetBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'followsMarket':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(bool),
          ) as bool;
          result.followsMarket = valueDes;
          break;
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
        case r'quantity':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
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
        case r'priceUpdatedAt':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(DateTime),
          ) as DateTime;
          result.priceUpdatedAt = valueDes;
          break;
        case r'isArchived':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(bool),
          ) as bool;
          result.isArchived = valueDes;
          break;
        case r'version':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.version = valueDes;
          break;
        case r'createdAt':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(DateTime),
          ) as DateTime;
          result.createdAt = valueDes;
          break;
        case r'value':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(Money),
          ) as Money;
          result.value.replace(valueDes);
          break;
        case r'cost':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(Money),
          ) as Money?;
          if (valueDes == null) continue;
          result.cost.replace(valueDes);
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
  Asset deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = AssetBuilder();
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


