//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:simpul_api/src/model/date.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'report_cashflow_point.g.dart';

/// ReportCashflowPoint
///
/// Properties:
/// * [start] 
/// * [inflowMinor] 
/// * [outflowMinor] 
/// * [netMinor] 
@BuiltValue()
abstract class ReportCashflowPoint implements Built<ReportCashflowPoint, ReportCashflowPointBuilder> {
  @BuiltValueField(wireName: r'start')
  Date get start;

  @BuiltValueField(wireName: r'inflowMinor')
  int get inflowMinor;

  @BuiltValueField(wireName: r'outflowMinor')
  int get outflowMinor;

  @BuiltValueField(wireName: r'netMinor')
  int get netMinor;

  ReportCashflowPoint._();

  factory ReportCashflowPoint([void updates(ReportCashflowPointBuilder b)]) = _$ReportCashflowPoint;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(ReportCashflowPointBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<ReportCashflowPoint> get serializer => _$ReportCashflowPointSerializer();
}

class _$ReportCashflowPointSerializer implements PrimitiveSerializer<ReportCashflowPoint> {
  @override
  final Iterable<Type> types = const [ReportCashflowPoint, _$ReportCashflowPoint];

  @override
  final String wireName = r'ReportCashflowPoint';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    ReportCashflowPoint object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'start';
    yield serializers.serialize(
      object.start,
      specifiedType: const FullType(Date),
    );
    yield r'inflowMinor';
    yield serializers.serialize(
      object.inflowMinor,
      specifiedType: const FullType(int),
    );
    yield r'outflowMinor';
    yield serializers.serialize(
      object.outflowMinor,
      specifiedType: const FullType(int),
    );
    yield r'netMinor';
    yield serializers.serialize(
      object.netMinor,
      specifiedType: const FullType(int),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    ReportCashflowPoint object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required ReportCashflowPointBuilder result,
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
        case r'inflowMinor':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.inflowMinor = valueDes;
          break;
        case r'outflowMinor':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.outflowMinor = valueDes;
          break;
        case r'netMinor':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.netMinor = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  ReportCashflowPoint deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = ReportCashflowPointBuilder();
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


