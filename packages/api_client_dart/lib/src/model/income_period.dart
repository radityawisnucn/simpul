//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:simpul_api/src/model/date.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'income_period.g.dart';

/// Calendar days in the user's timezone, both included (BR-21).
///
/// Properties:
/// * [start] 
/// * [end] 
/// * [frequency] 
@BuiltValue()
abstract class IncomePeriod implements Built<IncomePeriod, IncomePeriodBuilder> {
  @BuiltValueField(wireName: r'start')
  Date get start;

  @BuiltValueField(wireName: r'end')
  Date get end;

  @BuiltValueField(wireName: r'frequency')
  IncomePeriodFrequencyEnum get frequency;
  // enum frequencyEnum {  DAILY,  WEEKLY,  BIWEEKLY,  MONTHLY,  };

  IncomePeriod._();

  factory IncomePeriod([void updates(IncomePeriodBuilder b)]) = _$IncomePeriod;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(IncomePeriodBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<IncomePeriod> get serializer => _$IncomePeriodSerializer();
}

class _$IncomePeriodSerializer implements PrimitiveSerializer<IncomePeriod> {
  @override
  final Iterable<Type> types = const [IncomePeriod, _$IncomePeriod];

  @override
  final String wireName = r'IncomePeriod';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    IncomePeriod object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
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
    yield r'frequency';
    yield serializers.serialize(
      object.frequency,
      specifiedType: const FullType(IncomePeriodFrequencyEnum),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    IncomePeriod object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required IncomePeriodBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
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
        case r'frequency':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(IncomePeriodFrequencyEnum),
          ) as IncomePeriodFrequencyEnum;
          result.frequency = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  IncomePeriod deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = IncomePeriodBuilder();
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


class IncomePeriodFrequencyEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'DAILY')
  static const IncomePeriodFrequencyEnum DAILY = _$incomePeriodFrequencyEnum_DAILY;
  @BuiltValueEnumConst(wireName: r'WEEKLY')
  static const IncomePeriodFrequencyEnum WEEKLY = _$incomePeriodFrequencyEnum_WEEKLY;
  @BuiltValueEnumConst(wireName: r'BIWEEKLY')
  static const IncomePeriodFrequencyEnum BIWEEKLY = _$incomePeriodFrequencyEnum_BIWEEKLY;
  @BuiltValueEnumConst(wireName: r'MONTHLY')
  static const IncomePeriodFrequencyEnum MONTHLY = _$incomePeriodFrequencyEnum_MONTHLY;

  static Serializer<IncomePeriodFrequencyEnum> get serializer => _$incomePeriodFrequencyEnumSerializer;

  const IncomePeriodFrequencyEnum._(String name): super(name);

  static BuiltSet<IncomePeriodFrequencyEnum> get values => _$incomePeriodFrequencyEnumValues;
  static IncomePeriodFrequencyEnum valueOf(String name) => _$incomePeriodFrequencyEnumValueOf(name);
}

