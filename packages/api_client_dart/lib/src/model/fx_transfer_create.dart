//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'fx_transfer_create.g.dart';

/// FxTransferCreate
///
/// Properties:
/// * [fromAccountId] 
/// * [fromEnvelopeId] - Budgeted source only (400 ENVELOPE_NOT_ALLOWED on a tracking account); Free Funds when absent.
/// * [toAccountId] 
/// * [toEnvelopeId] - Budgeted target only (400 ENVELOPE_NOT_ALLOWED on a tracking account); Free Funds when absent.
/// * [amountOutMinor] - Leaves the source, in the source's currency.
/// * [amountInMinor] - Arrives in the target, in the target's currency.
/// * [occurredAt] - Between five years ago and five minutes from now.
/// * [note] 
@BuiltValue()
abstract class FxTransferCreate implements Built<FxTransferCreate, FxTransferCreateBuilder> {
  @BuiltValueField(wireName: r'fromAccountId')
  String get fromAccountId;

  /// Budgeted source only (400 ENVELOPE_NOT_ALLOWED on a tracking account); Free Funds when absent.
  @BuiltValueField(wireName: r'fromEnvelopeId')
  String? get fromEnvelopeId;

  @BuiltValueField(wireName: r'toAccountId')
  String get toAccountId;

  /// Budgeted target only (400 ENVELOPE_NOT_ALLOWED on a tracking account); Free Funds when absent.
  @BuiltValueField(wireName: r'toEnvelopeId')
  String? get toEnvelopeId;

  /// Leaves the source, in the source's currency.
  @BuiltValueField(wireName: r'amountOutMinor')
  int get amountOutMinor;

  /// Arrives in the target, in the target's currency.
  @BuiltValueField(wireName: r'amountInMinor')
  int get amountInMinor;

  /// Between five years ago and five minutes from now.
  @BuiltValueField(wireName: r'occurredAt')
  DateTime get occurredAt;

  @BuiltValueField(wireName: r'note')
  String? get note;

  FxTransferCreate._();

  factory FxTransferCreate([void updates(FxTransferCreateBuilder b)]) = _$FxTransferCreate;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(FxTransferCreateBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<FxTransferCreate> get serializer => _$FxTransferCreateSerializer();
}

class _$FxTransferCreateSerializer implements PrimitiveSerializer<FxTransferCreate> {
  @override
  final Iterable<Type> types = const [FxTransferCreate, _$FxTransferCreate];

  @override
  final String wireName = r'FxTransferCreate';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    FxTransferCreate object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'fromAccountId';
    yield serializers.serialize(
      object.fromAccountId,
      specifiedType: const FullType(String),
    );
    if (object.fromEnvelopeId != null) {
      yield r'fromEnvelopeId';
      yield serializers.serialize(
        object.fromEnvelopeId,
        specifiedType: const FullType.nullable(String),
      );
    }
    yield r'toAccountId';
    yield serializers.serialize(
      object.toAccountId,
      specifiedType: const FullType(String),
    );
    if (object.toEnvelopeId != null) {
      yield r'toEnvelopeId';
      yield serializers.serialize(
        object.toEnvelopeId,
        specifiedType: const FullType.nullable(String),
      );
    }
    yield r'amountOutMinor';
    yield serializers.serialize(
      object.amountOutMinor,
      specifiedType: const FullType(int),
    );
    yield r'amountInMinor';
    yield serializers.serialize(
      object.amountInMinor,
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
    FxTransferCreate object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required FxTransferCreateBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'fromAccountId':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.fromAccountId = valueDes;
          break;
        case r'fromEnvelopeId':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.fromEnvelopeId = valueDes;
          break;
        case r'toAccountId':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.toAccountId = valueDes;
          break;
        case r'toEnvelopeId':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.toEnvelopeId = valueDes;
          break;
        case r'amountOutMinor':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.amountOutMinor = valueDes;
          break;
        case r'amountInMinor':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.amountInMinor = valueDes;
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
  FxTransferCreate deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = FxTransferCreateBuilder();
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


