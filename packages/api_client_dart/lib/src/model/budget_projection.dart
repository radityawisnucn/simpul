//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'budget_projection.g.dart';

/// BudgetProjection
///
/// Properties:
/// * [expectedLeftMinor] - Expected money left until payday (BR-31).
@BuiltValue()
abstract class BudgetProjection implements Built<BudgetProjection, BudgetProjectionBuilder> {
  /// Expected money left until payday (BR-31).
  @BuiltValueField(wireName: r'expectedLeftMinor')
  int get expectedLeftMinor;

  BudgetProjection._();

  factory BudgetProjection([void updates(BudgetProjectionBuilder b)]) = _$BudgetProjection;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(BudgetProjectionBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<BudgetProjection> get serializer => _$BudgetProjectionSerializer();
}

class _$BudgetProjectionSerializer implements PrimitiveSerializer<BudgetProjection> {
  @override
  final Iterable<Type> types = const [BudgetProjection, _$BudgetProjection];

  @override
  final String wireName = r'BudgetProjection';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    BudgetProjection object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'expectedLeftMinor';
    yield serializers.serialize(
      object.expectedLeftMinor,
      specifiedType: const FullType(int),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    BudgetProjection object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required BudgetProjectionBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'expectedLeftMinor':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.expectedLeftMinor = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  BudgetProjection deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = BudgetProjectionBuilder();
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


