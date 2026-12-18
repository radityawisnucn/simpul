//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:simpul_api/src/model/asset_class.dart';
import 'package:simpul_api/src/model/money.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'wealth_allocation.g.dart';

/// WealthAllocation
///
/// Properties:
/// * [assetClass] 
/// * [value] 
/// * [sharePct] - Share of the total investments with one decimal (\"33.3\").
@BuiltValue()
abstract class WealthAllocation implements Built<WealthAllocation, WealthAllocationBuilder> {
  @BuiltValueField(wireName: r'assetClass')
  AssetClass get assetClass;
  // enum assetClassEnum {  STOCK,  CRYPTO,  MUTUAL_FUND,  GOLD,  DEPOSIT,  DEBT,  };

  @BuiltValueField(wireName: r'value')
  Money get value;

  /// Share of the total investments with one decimal (\"33.3\").
  @BuiltValueField(wireName: r'sharePct')
  String get sharePct;

  WealthAllocation._();

  factory WealthAllocation([void updates(WealthAllocationBuilder b)]) = _$WealthAllocation;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(WealthAllocationBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<WealthAllocation> get serializer => _$WealthAllocationSerializer();
}

class _$WealthAllocationSerializer implements PrimitiveSerializer<WealthAllocation> {
  @override
  final Iterable<Type> types = const [WealthAllocation, _$WealthAllocation];

  @override
  final String wireName = r'WealthAllocation';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    WealthAllocation object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'assetClass';
    yield serializers.serialize(
      object.assetClass,
      specifiedType: const FullType(AssetClass),
    );
    yield r'value';
    yield serializers.serialize(
      object.value,
      specifiedType: const FullType(Money),
    );
    yield r'sharePct';
    yield serializers.serialize(
      object.sharePct,
      specifiedType: const FullType(String),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    WealthAllocation object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required WealthAllocationBuilder result,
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
        case r'value':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(Money),
          ) as Money;
          result.value.replace(valueDes);
          break;
        case r'sharePct':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.sharePct = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  WealthAllocation deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = WealthAllocationBuilder();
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


