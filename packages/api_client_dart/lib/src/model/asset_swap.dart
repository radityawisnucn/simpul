//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'asset_swap.g.dart';

/// AssetSwap
///
/// Properties:
/// * [fromId] 
/// * [fromVersion] 
/// * [fromQuantity] - Units taken, shares for a stock.
/// * [toId] 
/// * [toVersion] 
/// * [toQuantity] - Units that arrive.
@BuiltValue()
abstract class AssetSwap implements Built<AssetSwap, AssetSwapBuilder> {
  @BuiltValueField(wireName: r'fromId')
  String get fromId;

  @BuiltValueField(wireName: r'fromVersion')
  int get fromVersion;

  /// Units taken, shares for a stock.
  @BuiltValueField(wireName: r'fromQuantity')
  String get fromQuantity;

  @BuiltValueField(wireName: r'toId')
  String get toId;

  @BuiltValueField(wireName: r'toVersion')
  int get toVersion;

  /// Units that arrive.
  @BuiltValueField(wireName: r'toQuantity')
  String get toQuantity;

  AssetSwap._();

  factory AssetSwap([void updates(AssetSwapBuilder b)]) = _$AssetSwap;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(AssetSwapBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<AssetSwap> get serializer => _$AssetSwapSerializer();
}

class _$AssetSwapSerializer implements PrimitiveSerializer<AssetSwap> {
  @override
  final Iterable<Type> types = const [AssetSwap, _$AssetSwap];

  @override
  final String wireName = r'AssetSwap';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    AssetSwap object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'fromId';
    yield serializers.serialize(
      object.fromId,
      specifiedType: const FullType(String),
    );
    yield r'fromVersion';
    yield serializers.serialize(
      object.fromVersion,
      specifiedType: const FullType(int),
    );
    yield r'fromQuantity';
    yield serializers.serialize(
      object.fromQuantity,
      specifiedType: const FullType(String),
    );
    yield r'toId';
    yield serializers.serialize(
      object.toId,
      specifiedType: const FullType(String),
    );
    yield r'toVersion';
    yield serializers.serialize(
      object.toVersion,
      specifiedType: const FullType(int),
    );
    yield r'toQuantity';
    yield serializers.serialize(
      object.toQuantity,
      specifiedType: const FullType(String),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    AssetSwap object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required AssetSwapBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'fromId':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.fromId = valueDes;
          break;
        case r'fromVersion':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.fromVersion = valueDes;
          break;
        case r'fromQuantity':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.fromQuantity = valueDes;
          break;
        case r'toId':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.toId = valueDes;
          break;
        case r'toVersion':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.toVersion = valueDes;
          break;
        case r'toQuantity':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.toQuantity = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  AssetSwap deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = AssetSwapBuilder();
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


