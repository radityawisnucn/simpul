//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'envelope_transfer_create.g.dart';

/// EnvelopeTransferCreate
///
/// Properties:
/// * [accountId] 
/// * [fromEnvelopeId] 
/// * [toEnvelopeId] 
/// * [amountMinor] 
/// * [occurredAt] - Between five years ago and five minutes from now.
/// * [note] 
@BuiltValue()
abstract class EnvelopeTransferCreate implements Built<EnvelopeTransferCreate, EnvelopeTransferCreateBuilder> {
  @BuiltValueField(wireName: r'accountId')
  String get accountId;

  @BuiltValueField(wireName: r'fromEnvelopeId')
  String get fromEnvelopeId;

  @BuiltValueField(wireName: r'toEnvelopeId')
  String get toEnvelopeId;

  @BuiltValueField(wireName: r'amountMinor')
  int get amountMinor;

  /// Between five years ago and five minutes from now.
  @BuiltValueField(wireName: r'occurredAt')
  DateTime get occurredAt;

  @BuiltValueField(wireName: r'note')
  String? get note;

  EnvelopeTransferCreate._();

  factory EnvelopeTransferCreate([void updates(EnvelopeTransferCreateBuilder b)]) = _$EnvelopeTransferCreate;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(EnvelopeTransferCreateBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<EnvelopeTransferCreate> get serializer => _$EnvelopeTransferCreateSerializer();
}

class _$EnvelopeTransferCreateSerializer implements PrimitiveSerializer<EnvelopeTransferCreate> {
  @override
  final Iterable<Type> types = const [EnvelopeTransferCreate, _$EnvelopeTransferCreate];

  @override
  final String wireName = r'EnvelopeTransferCreate';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    EnvelopeTransferCreate object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'accountId';
    yield serializers.serialize(
      object.accountId,
      specifiedType: const FullType(String),
    );
    yield r'fromEnvelopeId';
    yield serializers.serialize(
      object.fromEnvelopeId,
      specifiedType: const FullType(String),
    );
    yield r'toEnvelopeId';
    yield serializers.serialize(
      object.toEnvelopeId,
      specifiedType: const FullType(String),
    );
    yield r'amountMinor';
    yield serializers.serialize(
      object.amountMinor,
      specifiedType: const FullType(int),
    );
    yield r'occurredAt';
    yield serializers.serialize(
      object.occurredAt,
      specifiedType: const FullType(DateTime),
    );
    if (object.note != null) {
      yield r'note';
      yield serializers.serialize(
        object.note,
        specifiedType: const FullType(String),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    EnvelopeTransferCreate object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required EnvelopeTransferCreateBuilder result,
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
        case r'fromEnvelopeId':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.fromEnvelopeId = valueDes;
          break;
        case r'toEnvelopeId':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.toEnvelopeId = valueDes;
          break;
        case r'amountMinor':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.amountMinor = valueDes;
          break;
        case r'occurredAt':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(DateTime),
          ) as DateTime;
          result.occurredAt = valueDes;
          break;
        case r'note':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.note = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  EnvelopeTransferCreate deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = EnvelopeTransferCreateBuilder();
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


