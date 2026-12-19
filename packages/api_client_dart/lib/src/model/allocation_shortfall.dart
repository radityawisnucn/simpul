//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'allocation_shortfall.g.dart';

/// AllocationShortfall
///
/// Properties:
/// * [envelopeId] 
/// * [suggestedMinor] 
/// * [basis] - LIMIT is what the Budget may still spend in its window; TARGET is the SAVINGS contribution per income period.
@BuiltValue()
abstract class AllocationShortfall implements Built<AllocationShortfall, AllocationShortfallBuilder> {
  @BuiltValueField(wireName: r'envelopeId')
  String get envelopeId;

  @BuiltValueField(wireName: r'suggestedMinor')
  int get suggestedMinor;

  /// LIMIT is what the Budget may still spend in its window; TARGET is the SAVINGS contribution per income period.
  @BuiltValueField(wireName: r'basis')
  AllocationShortfallBasisEnum get basis;
  // enum basisEnum {  LIMIT,  TARGET,  };

  AllocationShortfall._();

  factory AllocationShortfall([void updates(AllocationShortfallBuilder b)]) = _$AllocationShortfall;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(AllocationShortfallBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<AllocationShortfall> get serializer => _$AllocationShortfallSerializer();
}

class _$AllocationShortfallSerializer implements PrimitiveSerializer<AllocationShortfall> {
  @override
  final Iterable<Type> types = const [AllocationShortfall, _$AllocationShortfall];

  @override
  final String wireName = r'AllocationShortfall';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    AllocationShortfall object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'envelopeId';
    yield serializers.serialize(
      object.envelopeId,
      specifiedType: const FullType(String),
    );
    yield r'suggestedMinor';
    yield serializers.serialize(
      object.suggestedMinor,
      specifiedType: const FullType(int),
    );
    yield r'basis';
    yield serializers.serialize(
      object.basis,
      specifiedType: const FullType(AllocationShortfallBasisEnum),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    AllocationShortfall object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required AllocationShortfallBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'envelopeId':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.envelopeId = valueDes;
          break;
        case r'suggestedMinor':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.suggestedMinor = valueDes;
          break;
        case r'basis':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(AllocationShortfallBasisEnum),
          ) as AllocationShortfallBasisEnum;
          result.basis = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  AllocationShortfall deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = AllocationShortfallBuilder();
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


/// LIMIT is what the Budget may still spend in its window; TARGET is the SAVINGS contribution per income period.
class AllocationShortfallBasisEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'LIMIT')
  static const AllocationShortfallBasisEnum LIMIT = _$allocationShortfallBasisEnum_LIMIT;
  @BuiltValueEnumConst(wireName: r'TARGET')
  static const AllocationShortfallBasisEnum TARGET = _$allocationShortfallBasisEnum_TARGET;

  static Serializer<AllocationShortfallBasisEnum> get serializer => _$allocationShortfallBasisEnumSerializer;

  const AllocationShortfallBasisEnum._(String name): super(name);

  static BuiltSet<AllocationShortfallBasisEnum> get values => _$allocationShortfallBasisEnumValues;
  static AllocationShortfallBasisEnum valueOf(String name) => _$allocationShortfallBasisEnumValueOf(name);
}

