//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:simpul_api/src/model/date.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'report_streak.g.dart';

/// ReportStreak
///
/// Properties:
/// * [today] - The user's local date.
/// * [currentDays] - Days in a row up to today, or up to yesterday while nothing is recorded today.
/// * [longestDays] 
/// * [totalDays] 
/// * [days] - Ascending.
@BuiltValue()
abstract class ReportStreak implements Built<ReportStreak, ReportStreakBuilder> {
  /// The user's local date.
  @BuiltValueField(wireName: r'today')
  Date get today;

  /// Days in a row up to today, or up to yesterday while nothing is recorded today.
  @BuiltValueField(wireName: r'currentDays')
  int get currentDays;

  @BuiltValueField(wireName: r'longestDays')
  int get longestDays;

  @BuiltValueField(wireName: r'totalDays')
  int get totalDays;

  /// Ascending.
  @BuiltValueField(wireName: r'days')
  BuiltList<Date> get days;

  ReportStreak._();

  factory ReportStreak([void updates(ReportStreakBuilder b)]) = _$ReportStreak;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(ReportStreakBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<ReportStreak> get serializer => _$ReportStreakSerializer();
}

class _$ReportStreakSerializer implements PrimitiveSerializer<ReportStreak> {
  @override
  final Iterable<Type> types = const [ReportStreak, _$ReportStreak];

  @override
  final String wireName = r'ReportStreak';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    ReportStreak object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'today';
    yield serializers.serialize(
      object.today,
      specifiedType: const FullType(Date),
    );
    yield r'currentDays';
    yield serializers.serialize(
      object.currentDays,
      specifiedType: const FullType(int),
    );
    yield r'longestDays';
    yield serializers.serialize(
      object.longestDays,
      specifiedType: const FullType(int),
    );
    yield r'totalDays';
    yield serializers.serialize(
      object.totalDays,
      specifiedType: const FullType(int),
    );
    yield r'days';
    yield serializers.serialize(
      object.days,
      specifiedType: const FullType(BuiltList, [FullType(Date)]),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    ReportStreak object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required ReportStreakBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'today':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(Date),
          ) as Date;
          result.today = valueDes;
          break;
        case r'currentDays':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.currentDays = valueDes;
          break;
        case r'longestDays':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.longestDays = valueDes;
          break;
        case r'totalDays':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.totalDays = valueDes;
          break;
        case r'days':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(Date)]),
          ) as BuiltList<Date>;
          result.days.replace(valueDes);
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  ReportStreak deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = ReportStreakBuilder();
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


