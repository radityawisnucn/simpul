//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'allocation_line.g.dart';

/// AllocationLine
///
/// Properties:
/// * [envelopeId] - A Budget; not Free Funds.
/// * [amountMinor] 
@BuiltValue()
abstract class AllocationLine implements Built<AllocationLine, AllocationLineBuilder> {
  /// A Budget; not Free Funds.
  @BuiltValueField(wireName: r'envelopeId')
  String get envelopeId;

  @BuiltValueField(wireName: r'amountMinor')
  int get amountMinor;

  AllocationLine._();

  factory AllocationLine([void updates(AllocationLineBuilder b)]) = _$AllocationLine;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(AllocationLineBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<AllocationLine> get serializer => _$AllocationLineSerializer();
}

class _$AllocationLineSerializer implements PrimitiveSerializer<AllocationLine> {
  @override
  final Iterable<Type> types = const [AllocationLine, _$AllocationLine];

  @override
  final String wireName = r'AllocationLine';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    AllocationLine object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'envelopeId';
    yield serializers.serialize(
      object.envelopeId,
      specifiedType: const FullType(String),
    );
    yield r'amountMinor';
    yield serializers.serialize(
      object.amountMinor,
      specifiedType: const FullType(int),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    AllocationLine object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required AllocationLineBuilder result,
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
        case r'amountMinor':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.amountMinor = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  AllocationLine deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = AllocationLineBuilder();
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


