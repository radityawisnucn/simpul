//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'expense_create.g.dart';

/// ExpenseCreate
///
/// Properties:
/// * [accountId] 
/// * [envelopeId] - Budgeted account only (400 ENVELOPE_NOT_ALLOWED on a tracking account); Free Funds when absent.
/// * [amountMinor] 
/// * [occurredAt] - Between five years ago and five minutes from now.
/// * [categoryId] - An EXPENSE category; defaults to the default category of the Budget (BR-10).
/// * [note] 
@BuiltValue()
abstract class ExpenseCreate implements Built<ExpenseCreate, ExpenseCreateBuilder> {
  @BuiltValueField(wireName: r'accountId')
  String get accountId;

  /// Budgeted account only (400 ENVELOPE_NOT_ALLOWED on a tracking account); Free Funds when absent.
  @BuiltValueField(wireName: r'envelopeId')
  String? get envelopeId;

  @BuiltValueField(wireName: r'amountMinor')
  int get amountMinor;

  /// Between five years ago and five minutes from now.
  @BuiltValueField(wireName: r'occurredAt')
  DateTime get occurredAt;

  /// An EXPENSE category; defaults to the default category of the Budget (BR-10).
  @BuiltValueField(wireName: r'categoryId')
  String? get categoryId;

  @BuiltValueField(wireName: r'note')
  String? get note;

  ExpenseCreate._();

  factory ExpenseCreate([void updates(ExpenseCreateBuilder b)]) = _$ExpenseCreate;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(ExpenseCreateBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<ExpenseCreate> get serializer => _$ExpenseCreateSerializer();
}

class _$ExpenseCreateSerializer implements PrimitiveSerializer<ExpenseCreate> {
  @override
  final Iterable<Type> types = const [ExpenseCreate, _$ExpenseCreate];

  @override
  final String wireName = r'ExpenseCreate';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    ExpenseCreate object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'accountId';
    yield serializers.serialize(
      object.accountId,
      specifiedType: const FullType(String),
    );
    if (object.envelopeId != null) {
      yield r'envelopeId';
      yield serializers.serialize(
        object.envelopeId,
        specifiedType: const FullType(String),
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
    ExpenseCreate object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required ExpenseCreateBuilder result,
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
        case r'envelopeId':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.envelopeId = valueDes;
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
  ExpenseCreate deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = ExpenseCreateBuilder();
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


