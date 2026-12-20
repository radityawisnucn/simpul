//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:simpul_api/src/model/date.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'report_period.g.dart';

/// Calendar days in the user's timezone, both included (BR-21).
///
/// Properties:
/// * [start] 
/// * [end] 
@BuiltValue()
abstract class ReportPeriod implements Built<ReportPeriod, ReportPeriodBuilder> {
  @BuiltValueField(wireName: r'start')
  Date get start;

  @BuiltValueField(wireName: r'end')
  Date get end;

  ReportPeriod._();

  factory ReportPeriod([void updates(ReportPeriodBuilder b)]) = _$ReportPeriod;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(ReportPeriodBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<ReportPeriod> get serializer => _$ReportPeriodSerializer();
}

class _$ReportPeriodSerializer implements PrimitiveSerializer<ReportPeriod> {
  @override
  final Iterable<Type> types = const [ReportPeriod, _$ReportPeriod];

  @override
  final String wireName = r'ReportPeriod';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    ReportPeriod object, {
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
  }

  @override
  Object serialize(
    Serializers serializers,
    ReportPeriod object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required ReportPeriodBuilder result,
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
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  ReportPeriod deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = ReportPeriodBuilder();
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


