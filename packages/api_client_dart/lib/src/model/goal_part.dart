//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'goal_part.g.dart';

/// GoalPart
///
/// Properties:
/// * [name] 
/// * [amountMinor] 
/// * [paid] - Covered in full, whatever is saved; false when absent (BR-53).
@BuiltValue()
abstract class GoalPart implements Built<GoalPart, GoalPartBuilder> {
  @BuiltValueField(wireName: r'name')
  String get name;

  @BuiltValueField(wireName: r'amountMinor')
  int get amountMinor;

  /// Covered in full, whatever is saved; false when absent (BR-53).
  @BuiltValueField(wireName: r'paid')
  bool? get paid;

  GoalPart._();

  factory GoalPart([void updates(GoalPartBuilder b)]) = _$GoalPart;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(GoalPartBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<GoalPart> get serializer => _$GoalPartSerializer();
}

class _$GoalPartSerializer implements PrimitiveSerializer<GoalPart> {
  @override
  final Iterable<Type> types = const [GoalPart, _$GoalPart];

  @override
  final String wireName = r'GoalPart';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    GoalPart object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'name';
    yield serializers.serialize(
      object.name,
      specifiedType: const FullType(String),
    );
    yield r'amountMinor';
    yield serializers.serialize(
      object.amountMinor,
      specifiedType: const FullType(int),
    );
    if (object.paid != null) {
      yield r'paid';
      yield serializers.serialize(
        object.paid,
        specifiedType: const FullType(bool),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    GoalPart object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required GoalPartBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'name':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.name = valueDes;
          break;
        case r'amountMinor':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.amountMinor = valueDes;
          break;
        case r'paid':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(bool),
          ) as bool?;
          if (valueDes == null) continue;
          result.paid = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  GoalPart deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = GoalPartBuilder();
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


