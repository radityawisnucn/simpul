//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'ratio.g.dart';

/// Ratio
///
/// Properties:
/// * [needs] 
/// * [wants] 
/// * [savings] 
@BuiltValue()
abstract class Ratio implements Built<Ratio, RatioBuilder> {
  @BuiltValueField(wireName: r'needs')
  int get needs;

  @BuiltValueField(wireName: r'wants')
  int get wants;

  @BuiltValueField(wireName: r'savings')
  int get savings;

  Ratio._();

  factory Ratio([void updates(RatioBuilder b)]) = _$Ratio;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(RatioBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<Ratio> get serializer => _$RatioSerializer();
}

class _$RatioSerializer implements PrimitiveSerializer<Ratio> {
  @override
  final Iterable<Type> types = const [Ratio, _$Ratio];

  @override
  final String wireName = r'Ratio';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    Ratio object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'needs';
    yield serializers.serialize(
      object.needs,
      specifiedType: const FullType(int),
    );
    yield r'wants';
    yield serializers.serialize(
      object.wants,
      specifiedType: const FullType(int),
    );
    yield r'savings';
    yield serializers.serialize(
      object.savings,
      specifiedType: const FullType(int),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    Ratio object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required RatioBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'needs':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.needs = valueDes;
          break;
        case r'wants':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.wants = valueDes;
          break;
        case r'savings':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.savings = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  Ratio deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = RatioBuilder();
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


