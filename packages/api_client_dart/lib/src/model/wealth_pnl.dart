//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:simpul_api/src/model/money.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'wealth_pnl.g.dart';

/// WealthPnl
///
/// Properties:
/// * [amount] 
/// * [pct] - Over the converted cost of the assets counted, one decimal. Null when that cost is 0.
@BuiltValue()
abstract class WealthPnl implements Built<WealthPnl, WealthPnlBuilder> {
  @BuiltValueField(wireName: r'amount')
  Money get amount;

  /// Over the converted cost of the assets counted, one decimal. Null when that cost is 0.
  @BuiltValueField(wireName: r'pct')
  String? get pct;

  WealthPnl._();

  factory WealthPnl([void updates(WealthPnlBuilder b)]) = _$WealthPnl;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(WealthPnlBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<WealthPnl> get serializer => _$WealthPnlSerializer();
}

class _$WealthPnlSerializer implements PrimitiveSerializer<WealthPnl> {
  @override
  final Iterable<Type> types = const [WealthPnl, _$WealthPnl];

  @override
  final String wireName = r'WealthPnl';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    WealthPnl object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'amount';
    yield serializers.serialize(
      object.amount,
      specifiedType: const FullType(Money),
    );
    yield r'pct';
    yield object.pct == null ? null : serializers.serialize(
      object.pct,
      specifiedType: const FullType.nullable(String),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    WealthPnl object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required WealthPnlBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'amount':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(Money),
          ) as Money;
          result.amount.replace(valueDes);
          break;
        case r'pct':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.pct = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  WealthPnl deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = WealthPnlBuilder();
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


