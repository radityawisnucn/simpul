//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'reconcile_result.g.dart';

/// ReconcileResult
///
/// Properties:
/// * [ok] - True when no invariant is broken.
/// * [violations] - Invariant name (`INV-1`, `INV-2a`, `INV-2b`, `INV-4`, `INV-7`, `INV-8`, `INV-9`) to the ids that break it. Empty when `ok`.
@BuiltValue()
abstract class ReconcileResult implements Built<ReconcileResult, ReconcileResultBuilder> {
  /// True when no invariant is broken.
  @BuiltValueField(wireName: r'ok')
  bool get ok;

  /// Invariant name (`INV-1`, `INV-2a`, `INV-2b`, `INV-4`, `INV-7`, `INV-8`, `INV-9`) to the ids that break it. Empty when `ok`.
  @BuiltValueField(wireName: r'violations')
  BuiltMap<String, BuiltList<String>> get violations;

  ReconcileResult._();

  factory ReconcileResult([void updates(ReconcileResultBuilder b)]) = _$ReconcileResult;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(ReconcileResultBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<ReconcileResult> get serializer => _$ReconcileResultSerializer();
}

class _$ReconcileResultSerializer implements PrimitiveSerializer<ReconcileResult> {
  @override
  final Iterable<Type> types = const [ReconcileResult, _$ReconcileResult];

  @override
  final String wireName = r'ReconcileResult';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    ReconcileResult object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'ok';
    yield serializers.serialize(
      object.ok,
      specifiedType: const FullType(bool),
    );
    yield r'violations';
    yield serializers.serialize(
      object.violations,
      specifiedType: const FullType(BuiltMap, [FullType(String), FullType(BuiltList, [FullType(String)])]),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    ReconcileResult object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required ReconcileResultBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'ok':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(bool),
          ) as bool;
          result.ok = valueDes;
          break;
        case r'violations':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltMap, [FullType(String), FullType(BuiltList, [FullType(String)])]),
          ) as BuiltMap<String, BuiltList<String>>;
          result.violations.replace(valueDes);
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  ReconcileResult deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = ReconcileResultBuilder();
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


