//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'account_transfer_create.g.dart';

/// AccountTransferCreate
///
/// Properties:
/// * [fromAccountId] 
/// * [fromEnvelopeId] - Budgeted source only (400 ENVELOPE_NOT_ALLOWED on a tracking account); Free Funds when absent.
/// * [toAccountId] 
/// * [toEnvelopeId] - Budgeted target only (400 ENVELOPE_NOT_ALLOWED on a tracking account). When absent (BR-14, D-73) the source Budget if both accounts are budgeted, Free Funds if only the target is budgeted, none on a tracking target.
/// * [amountMinor] 
/// * [occurredAt] - Between five years ago and five minutes from now.
/// * [note] 
@BuiltValue()
abstract class AccountTransferCreate implements Built<AccountTransferCreate, AccountTransferCreateBuilder> {
  @BuiltValueField(wireName: r'fromAccountId')
  String get fromAccountId;

  /// Budgeted source only (400 ENVELOPE_NOT_ALLOWED on a tracking account); Free Funds when absent.
  @BuiltValueField(wireName: r'fromEnvelopeId')
  String? get fromEnvelopeId;

  @BuiltValueField(wireName: r'toAccountId')
  String get toAccountId;

  /// Budgeted target only (400 ENVELOPE_NOT_ALLOWED on a tracking account). When absent (BR-14, D-73) the source Budget if both accounts are budgeted, Free Funds if only the target is budgeted, none on a tracking target.
  @BuiltValueField(wireName: r'toEnvelopeId')
  String? get toEnvelopeId;

  @BuiltValueField(wireName: r'amountMinor')
  int get amountMinor;

  /// Between five years ago and five minutes from now.
  @BuiltValueField(wireName: r'occurredAt')
  DateTime get occurredAt;

  @BuiltValueField(wireName: r'note')
  String? get note;

  AccountTransferCreate._();

  factory AccountTransferCreate([void updates(AccountTransferCreateBuilder b)]) = _$AccountTransferCreate;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(AccountTransferCreateBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<AccountTransferCreate> get serializer => _$AccountTransferCreateSerializer();
}

class _$AccountTransferCreateSerializer implements PrimitiveSerializer<AccountTransferCreate> {
  @override
  final Iterable<Type> types = const [AccountTransferCreate, _$AccountTransferCreate];

  @override
  final String wireName = r'AccountTransferCreate';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    AccountTransferCreate object, {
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
    AccountTransferCreate object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required AccountTransferCreateBuilder result,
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
  AccountTransferCreate deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = AccountTransferCreateBuilder();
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


