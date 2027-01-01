//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'report_ratio_kind.g.dart';

/// ReportRatioKind
///
/// Properties:
/// * [kind] 
/// * [spentMinor] - Spent on NEEDS and WANTS; on SAVINGS what was set aside (BR-39).
/// * [shareTenths] 
/// * [targetPercent] 
@BuiltValue()
abstract class ReportRatioKind implements Built<ReportRatioKind, ReportRatioKindBuilder> {
  @BuiltValueField(wireName: r'kind')
  ReportRatioKindKindEnum get kind;
  // enum kindEnum {  NEEDS,  WANTS,  SAVINGS,  };

  /// Spent on NEEDS and WANTS; on SAVINGS what was set aside (BR-39).
  @BuiltValueField(wireName: r'spentMinor')
  int get spentMinor;

  @BuiltValueField(wireName: r'shareTenths')
  int get shareTenths;

  @BuiltValueField(wireName: r'targetPercent')
  int get targetPercent;

  ReportRatioKind._();

  factory ReportRatioKind([void updates(ReportRatioKindBuilder b)]) = _$ReportRatioKind;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(ReportRatioKindBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<ReportRatioKind> get serializer => _$ReportRatioKindSerializer();
}

class _$ReportRatioKindSerializer implements PrimitiveSerializer<ReportRatioKind> {
  @override
  final Iterable<Type> types = const [ReportRatioKind, _$ReportRatioKind];

  @override
  final String wireName = r'ReportRatioKind';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    ReportRatioKind object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'kind';
    yield serializers.serialize(
      object.kind,
      specifiedType: const FullType(ReportRatioKindKindEnum),
    );
    yield r'spentMinor';
    yield serializers.serialize(
      object.spentMinor,
      specifiedType: const FullType(int),
    );
    yield r'shareTenths';
    yield serializers.serialize(
      object.shareTenths,
      specifiedType: const FullType(int),
    );
    yield r'targetPercent';
    yield serializers.serialize(
      object.targetPercent,
      specifiedType: const FullType(int),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    ReportRatioKind object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required ReportRatioKindBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'kind':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(ReportRatioKindKindEnum),
          ) as ReportRatioKindKindEnum;
          result.kind = valueDes;
          break;
        case r'spentMinor':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.spentMinor = valueDes;
          break;
        case r'shareTenths':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.shareTenths = valueDes;
          break;
        case r'targetPercent':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.targetPercent = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  ReportRatioKind deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = ReportRatioKindBuilder();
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


class ReportRatioKindKindEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'NEEDS')
  static const ReportRatioKindKindEnum NEEDS = _$reportRatioKindKindEnum_NEEDS;
  @BuiltValueEnumConst(wireName: r'WANTS')
  static const ReportRatioKindKindEnum WANTS = _$reportRatioKindKindEnum_WANTS;
  @BuiltValueEnumConst(wireName: r'SAVINGS')
  static const ReportRatioKindKindEnum SAVINGS = _$reportRatioKindKindEnum_SAVINGS;

  static Serializer<ReportRatioKindKindEnum> get serializer => _$reportRatioKindKindEnumSerializer;

  const ReportRatioKindKindEnum._(String name): super(name);

  static BuiltSet<ReportRatioKindKindEnum> get values => _$reportRatioKindKindEnumValues;
  static ReportRatioKindKindEnum valueOf(String name) => _$reportRatioKindKindEnumValueOf(name);
}

