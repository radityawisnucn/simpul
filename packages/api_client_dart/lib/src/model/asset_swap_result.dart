//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:simpul_api/src/model/asset.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'asset_swap_result.g.dart';

/// AssetSwapResult
///
/// Properties:
/// * [from] 
/// * [to] 
@BuiltValue()
abstract class AssetSwapResult implements Built<AssetSwapResult, AssetSwapResultBuilder> {
  @BuiltValueField(wireName: r'from')
  Asset get from;

  @BuiltValueField(wireName: r'to')
  Asset get to;

  AssetSwapResult._();

  factory AssetSwapResult([void updates(AssetSwapResultBuilder b)]) = _$AssetSwapResult;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(AssetSwapResultBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<AssetSwapResult> get serializer => _$AssetSwapResultSerializer();
}

class _$AssetSwapResultSerializer implements PrimitiveSerializer<AssetSwapResult> {
  @override
  final Iterable<Type> types = const [AssetSwapResult, _$AssetSwapResult];

  @override
  final String wireName = r'AssetSwapResult';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    AssetSwapResult object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'from';
    yield serializers.serialize(
      object.from,
      specifiedType: const FullType(Asset),
    );
    yield r'to';
    yield serializers.serialize(
      object.to,
      specifiedType: const FullType(Asset),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    AssetSwapResult object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required AssetSwapResultBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'from':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(Asset),
          ) as Asset;
          result.from.replace(valueDes);
          break;
        case r'to':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(Asset),
          ) as Asset;
          result.to.replace(valueDes);
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  AssetSwapResult deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = AssetSwapResultBuilder();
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


