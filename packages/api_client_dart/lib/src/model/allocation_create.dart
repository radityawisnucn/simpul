//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:simpul_api/src/model/allocation_line.dart';
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'allocation_create.g.dart';

/// AllocationCreate
///
/// Properties:
/// * [accountId] 
/// * [occurredAt] - Between five years ago and five minutes from now; now when absent.
/// * [lines] 
@BuiltValue()
abstract class AllocationCreate implements Built<AllocationCreate, AllocationCreateBuilder> {
  @BuiltValueField(wireName: r'accountId')
  String get accountId;

  /// Between five years ago and five minutes from now; now when absent.
  @BuiltValueField(wireName: r'occurredAt')
  DateTime? get occurredAt;

  @BuiltValueField(wireName: r'lines')
  BuiltList<AllocationLine> get lines;

  AllocationCreate._();

  factory AllocationCreate([void updates(AllocationCreateBuilder b)]) = _$AllocationCreate;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(AllocationCreateBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<AllocationCreate> get serializer => _$AllocationCreateSerializer();
}

class _$AllocationCreateSerializer implements PrimitiveSerializer<AllocationCreate> {
  @override
  final Iterable<Type> types = const [AllocationCreate, _$AllocationCreate];

  @override
  final String wireName = r'AllocationCreate';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    AllocationCreate object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'accountId';
    yield serializers.serialize(
      object.accountId,
      specifiedType: const FullType(String),
    );
    if (object.occurredAt != null) {
      yield r'occurredAt';
      yield serializers.serialize(
        object.occurredAt,
        specifiedType: const FullType(DateTime),
      );
    }
    yield r'lines';
    yield serializers.serialize(
      object.lines,
      specifiedType: const FullType(BuiltList, [FullType(AllocationLine)]),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    AllocationCreate object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required AllocationCreateBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'accountId':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.accountId = valueDes;
          break;
        case r'occurredAt':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(DateTime),
          ) as DateTime?;
          if (valueDes == null) continue;
          result.occurredAt = valueDes;
          break;
        case r'lines':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(AllocationLine)]),
          ) as BuiltList<AllocationLine>;
          result.lines.replace(valueDes);
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  AllocationCreate deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = AllocationCreateBuilder();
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


