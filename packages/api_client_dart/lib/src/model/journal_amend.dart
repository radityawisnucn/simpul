//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:simpul_api/src/model/allocation_line.dart';
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'journal_amend.g.dart';

/// The corrected journal in full. The original's type decides the ids: INCOME takes accountId; EXPENSE accountId and optionally envelopeId; ENVELOPE_TRANSFER accountId, fromEnvelopeId and toEnvelopeId; ACCOUNT_TRANSFER fromAccountId, toAccountId and optionally fromEnvelopeId and toEnvelopeId; FX_TRANSFER the same ids as ACCOUNT_TRANSFER plus amountInMinor, with amountMinor as the amount that leaves the source; ALLOCATION accountId and lines. Another id answers 400 NOT_ALLOWED, a missing one REQUIRED.
///
/// Properties:
/// * [accountId] 
/// * [envelopeId] 
/// * [lines] - ALLOCATION only, as in POST /allocations (1 to 30 lines); `amountMinor` is then not allowed.
/// * [fromAccountId] 
/// * [fromEnvelopeId] 
/// * [toAccountId] 
/// * [toEnvelopeId] 
/// * [amountInMinor] - FX_TRANSFER only, the amount that arrives in the target, in the target's currency.
/// * [amountMinor] 
/// * [occurredAt] - Between five years ago and five minutes from now.
/// * [categoryId] - INCOME or EXPENSE only (400 NOT_ALLOWED otherwise); absent or null keeps the category of the original.
/// * [note] 
@BuiltValue()
abstract class JournalAmend implements Built<JournalAmend, JournalAmendBuilder> {
  @BuiltValueField(wireName: r'accountId')
  String? get accountId;

  @BuiltValueField(wireName: r'envelopeId')
  String? get envelopeId;

  /// ALLOCATION only, as in POST /allocations (1 to 30 lines); `amountMinor` is then not allowed.
  @BuiltValueField(wireName: r'lines')
  BuiltList<AllocationLine>? get lines;

  @BuiltValueField(wireName: r'fromAccountId')
  String? get fromAccountId;

  @BuiltValueField(wireName: r'fromEnvelopeId')
  String? get fromEnvelopeId;

  @BuiltValueField(wireName: r'toAccountId')
  String? get toAccountId;

  @BuiltValueField(wireName: r'toEnvelopeId')
  String? get toEnvelopeId;

  /// FX_TRANSFER only, the amount that arrives in the target, in the target's currency.
  @BuiltValueField(wireName: r'amountInMinor')
  int? get amountInMinor;

  @BuiltValueField(wireName: r'amountMinor')
  int? get amountMinor;

  /// Between five years ago and five minutes from now.
  @BuiltValueField(wireName: r'occurredAt')
  DateTime get occurredAt;

  /// INCOME or EXPENSE only (400 NOT_ALLOWED otherwise); absent or null keeps the category of the original.
  @BuiltValueField(wireName: r'categoryId')
  String? get categoryId;

  @BuiltValueField(wireName: r'note')
  String? get note;

  JournalAmend._();

  factory JournalAmend([void updates(JournalAmendBuilder b)]) = _$JournalAmend;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(JournalAmendBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<JournalAmend> get serializer => _$JournalAmendSerializer();
}

class _$JournalAmendSerializer implements PrimitiveSerializer<JournalAmend> {
  @override
  final Iterable<Type> types = const [JournalAmend, _$JournalAmend];

  @override
  final String wireName = r'JournalAmend';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    JournalAmend object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    if (object.accountId != null) {
      yield r'accountId';
      yield serializers.serialize(
        object.accountId,
        specifiedType: const FullType(String),
      );
    }
    if (object.envelopeId != null) {
      yield r'envelopeId';
      yield serializers.serialize(
        object.envelopeId,
        specifiedType: const FullType(String),
      );
    }
    if (object.lines != null) {
      yield r'lines';
      yield serializers.serialize(
        object.lines,
        specifiedType: const FullType(BuiltList, [FullType(AllocationLine)]),
      );
    }
    if (object.fromAccountId != null) {
      yield r'fromAccountId';
      yield serializers.serialize(
        object.fromAccountId,
        specifiedType: const FullType(String),
      );
    }
    if (object.fromEnvelopeId != null) {
      yield r'fromEnvelopeId';
      yield serializers.serialize(
        object.fromEnvelopeId,
        specifiedType: const FullType(String),
      );
    }
    if (object.toAccountId != null) {
      yield r'toAccountId';
      yield serializers.serialize(
        object.toAccountId,
        specifiedType: const FullType(String),
      );
    }
    if (object.toEnvelopeId != null) {
      yield r'toEnvelopeId';
      yield serializers.serialize(
        object.toEnvelopeId,
        specifiedType: const FullType(String),
      );
    }
    if (object.amountInMinor != null) {
      yield r'amountInMinor';
      yield serializers.serialize(
        object.amountInMinor,
        specifiedType: const FullType(int),
      );
    }
    if (object.amountMinor != null) {
      yield r'amountMinor';
      yield serializers.serialize(
        object.amountMinor,
        specifiedType: const FullType(int),
      );
    }
    yield r'occurredAt';
    yield serializers.serialize(
      object.occurredAt,
      specifiedType: const FullType(DateTime),
    );
    if (object.categoryId != null) {
      yield r'categoryId';
      yield serializers.serialize(
        object.categoryId,
        specifiedType: const FullType.nullable(String),
      );
    }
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
    JournalAmend object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required JournalAmendBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'accountId':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.accountId = valueDes;
          break;
        case r'envelopeId':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.envelopeId = valueDes;
          break;
        case r'lines':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(BuiltList, [FullType(AllocationLine)]),
          ) as BuiltList<AllocationLine>?;
          if (valueDes == null) continue;
          result.lines.replace(valueDes);
          break;
        case r'fromAccountId':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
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
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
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
        case r'amountInMinor':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(int),
          ) as int?;
          if (valueDes == null) continue;
          result.amountInMinor = valueDes;
          break;
        case r'amountMinor':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(int),
          ) as int?;
          if (valueDes == null) continue;
          result.amountMinor = valueDes;
          break;
        case r'occurredAt':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(DateTime),
          ) as DateTime;
          result.occurredAt = valueDes;
          break;
        case r'categoryId':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.categoryId = valueDes;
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
  JournalAmend deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = JournalAmendBuilder();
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


