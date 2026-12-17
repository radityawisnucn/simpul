//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:simpul_api/src/model/budget_period.dart';
import 'package:simpul_api/src/model/date.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'budget_window.g.dart';

/// Calendar days in the user's timezone, both included (BR-21, BR-23).
///
/// Properties:
/// * [period] 
/// * [start] 
/// * [end] 
@BuiltValue()
abstract class BudgetWindow implements Built<BudgetWindow, BudgetWindowBuilder> {
  @BuiltValueField(wireName: r'period')
  BudgetPeriod get period;
  // enum periodEnum {  NONE,  DAILY,  WEEKLY,  MONTHLY,  };

  @BuiltValueField(wireName: r'start')
  Date get start;

  @BuiltValueField(wireName: r'end')
  Date get end;

  BudgetWindow._();

  factory BudgetWindow([void updates(BudgetWindowBuilder b)]) = _$BudgetWindow;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(BudgetWindowBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<BudgetWindow> get serializer => _$BudgetWindowSerializer();
}

class _$BudgetWindowSerializer implements PrimitiveSerializer<BudgetWindow> {
  @override
  final Iterable<Type> types = const [BudgetWindow, _$BudgetWindow];

  @override
  final String wireName = r'BudgetWindow';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    BudgetWindow object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'period';
    yield serializers.serialize(
      object.period,
      specifiedType: const FullType(BudgetPeriod),
    );
    yield r'start';
    yield serializers.serialize(
      object.start,
      specifiedType: const FullType(Date),
    );
    yield r'end';
    yield serializers.serialize(
      object.end,
      specifiedType: const FullType(Date),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    BudgetWindow object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required BudgetWindowBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'period':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BudgetPeriod),
          ) as BudgetPeriod;
          result.period = valueDes;
          break;
        case r'start':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(Date),
          ) as Date;
          result.start = valueDes;
          break;
        case r'end':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(Date),
          ) as Date;
          result.end = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  BudgetWindow deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = BudgetWindowBuilder();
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


