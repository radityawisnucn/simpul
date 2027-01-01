//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'market_price.g.dart';

/// MarketPrice
///
/// Properties:
/// * [symbol] 
/// * [usd] - Decimal string, per unit; per gram for gold.
/// * [idr] 
/// * [source_] 
/// * [fetchedAt] 
/// * [stale] 
@BuiltValue()
abstract class MarketPrice implements Built<MarketPrice, MarketPriceBuilder> {
  @BuiltValueField(wireName: r'symbol')
  String get symbol;

  /// Decimal string, per unit; per gram for gold.
  @BuiltValueField(wireName: r'usd')
  String get usd;

  @BuiltValueField(wireName: r'idr')
  String get idr;

  @BuiltValueField(wireName: r'source')
  String get source_;

  @BuiltValueField(wireName: r'fetchedAt')
  DateTime get fetchedAt;

  @BuiltValueField(wireName: r'stale')
  bool get stale;

  MarketPrice._();

  factory MarketPrice([void updates(MarketPriceBuilder b)]) = _$MarketPrice;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(MarketPriceBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<MarketPrice> get serializer => _$MarketPriceSerializer();
}

class _$MarketPriceSerializer implements PrimitiveSerializer<MarketPrice> {
  @override
  final Iterable<Type> types = const [MarketPrice, _$MarketPrice];

  @override
  final String wireName = r'MarketPrice';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    MarketPrice object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'symbol';
    yield serializers.serialize(
      object.symbol,
      specifiedType: const FullType(String),
    );
    yield r'usd';
    yield serializers.serialize(
      object.usd,
      specifiedType: const FullType(String),
    );
    yield r'idr';
    yield serializers.serialize(
      object.idr,
      specifiedType: const FullType(String),
    );
    yield r'source';
    yield serializers.serialize(
      object.source_,
      specifiedType: const FullType(String),
    );
    yield r'fetchedAt';
    yield serializers.serialize(
      object.fetchedAt,
      specifiedType: const FullType(DateTime),
    );
    yield r'stale';
    yield serializers.serialize(
      object.stale,
      specifiedType: const FullType(bool),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    MarketPrice object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required MarketPriceBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'symbol':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.symbol = valueDes;
          break;
        case r'usd':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.usd = valueDes;
          break;
        case r'idr':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.idr = valueDes;
          break;
        case r'source':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.source_ = valueDes;
          break;
        case r'fetchedAt':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(DateTime),
          ) as DateTime;
          result.fetchedAt = valueDes;
          break;
        case r'stale':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(bool),
          ) as bool;
          result.stale = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  MarketPrice deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = MarketPriceBuilder();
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


