//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'recurring_settle.g.dart';

/// RecurringSettle
///
/// Properties:
/// * [amountMinor] - Defaults to the item's amount.
/// * [occurredAt] - Defaults to now (BR-05).
@BuiltValue()
abstract class RecurringSettle implements Built<RecurringSettle, RecurringSettleBuilder> {
  /// Defaults to the item's amount.
  @BuiltValueField(wireName: r'amountMinor')
  int? get amountMinor;

  /// Defaults to now (BR-05).
  @BuiltValueField(wireName: r'occurredAt')
  DateTime? get occurredAt;

  RecurringSettle._();

  factory RecurringSettle([void updates(RecurringSettleBuilder b)]) = _$RecurringSettle;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(RecurringSettleBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<RecurringSettle> get serializer => _$RecurringSettleSerializer();
}

class _$RecurringSettleSerializer implements PrimitiveSerializer<RecurringSettle> {
  @override
  final Iterable<Type> types = const [RecurringSettle, _$RecurringSettle];

  @override
  final String wireName = r'RecurringSettle';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    RecurringSettle object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.amountMinor != null) {
      yield r'amountMinor';
      yield serializers.serialize(
        object.amountMinor,
        specifiedType: const FullType(int),
      );
    }
    if (object.occurredAt != null) {
      yield r'occurredAt';
      yield serializers.serialize(
        object.occurredAt,
        specifiedType: const FullType(DateTime),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    RecurringSettle object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required RecurringSettleBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'amountMinor':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(int),
          ) as int?;
          if (valueDes == null) continue;
          result.amountMinor = valueDes;
          break;
        case r'occurredAt':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(DateTime),
          ) as DateTime?;
          if (valueDes == null) continue;
          result.occurredAt = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  RecurringSettle deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = RecurringSettleBuilder();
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


