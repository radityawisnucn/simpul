//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:simpul_api/src/model/allocation_line.dart';
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'last_allocation.g.dart';

/// LastAllocation
///
/// Properties:
/// * [journalId] 
/// * [occurredAt] 
/// * [lines] 
@BuiltValue()
abstract class LastAllocation implements Built<LastAllocation, LastAllocationBuilder> {
  @BuiltValueField(wireName: r'journalId')
  String? get journalId;

  @BuiltValueField(wireName: r'occurredAt')
  DateTime? get occurredAt;

  @BuiltValueField(wireName: r'lines')
  BuiltList<AllocationLine> get lines;

  LastAllocation._();

  factory LastAllocation([void updates(LastAllocationBuilder b)]) = _$LastAllocation;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(LastAllocationBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<LastAllocation> get serializer => _$LastAllocationSerializer();
}

class _$LastAllocationSerializer implements PrimitiveSerializer<LastAllocation> {
  @override
  final Iterable<Type> types = const [LastAllocation, _$LastAllocation];

  @override
  final String wireName = r'LastAllocation';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    LastAllocation object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.journalId != null) {
      yield r'journalId';
      yield serializers.serialize(
        object.journalId,
        specifiedType: const FullType(String),
      );
    }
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
    LastAllocation object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required LastAllocationBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'journalId':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.journalId = valueDes;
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
  LastAllocation deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = LastAllocationBuilder();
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


