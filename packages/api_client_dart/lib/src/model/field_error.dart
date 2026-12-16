//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'field_error.g.dart';

/// FieldError
///
/// Properties:
/// * [field] - Request field name (e.g. email, password, displayName), or the header name X-Client or Idempotency-Key when that header is missing or invalid.
/// * [code] - Machine-readable reason. Emitted today: REQUIRED, INVALID, TOO_SHORT, TOO_LONG, TOO_COMMON, NOT_ALLOWED (the field may not be sent for this resource, e.g. a Pocket's currency), NOT_A_WALLET (parentAccountId or parentRef names a Pocket, not a Wallet), UNKNOWN (an institutionCode or a reference that names nothing), DUPLICATE (a clientRef, or an allocation, sent twice), NOT_BUDGETED (an allocation to a tracking account), HAS_POCKETS (an allocation to a Wallet with Pockets). Not an enum so clients keep accepting codes added later.
@BuiltValue()
abstract class FieldError implements Built<FieldError, FieldErrorBuilder> {
  /// Request field name (e.g. email, password, displayName), or the header name X-Client or Idempotency-Key when that header is missing or invalid.
  @BuiltValueField(wireName: r'field')
  String get field;

  /// Machine-readable reason. Emitted today: REQUIRED, INVALID, TOO_SHORT, TOO_LONG, TOO_COMMON, NOT_ALLOWED (the field may not be sent for this resource, e.g. a Pocket's currency), NOT_A_WALLET (parentAccountId or parentRef names a Pocket, not a Wallet), UNKNOWN (an institutionCode or a reference that names nothing), DUPLICATE (a clientRef, or an allocation, sent twice), NOT_BUDGETED (an allocation to a tracking account), HAS_POCKETS (an allocation to a Wallet with Pockets). Not an enum so clients keep accepting codes added later.
  @BuiltValueField(wireName: r'code')
  String get code;

  FieldError._();

  factory FieldError([void updates(FieldErrorBuilder b)]) = _$FieldError;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(FieldErrorBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<FieldError> get serializer => _$FieldErrorSerializer();
}

class _$FieldErrorSerializer implements PrimitiveSerializer<FieldError> {
  @override
  final Iterable<Type> types = const [FieldError, _$FieldError];

  @override
  final String wireName = r'FieldError';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    FieldError object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'field';
    yield serializers.serialize(
      object.field,
      specifiedType: const FullType(String),
    );
    yield r'code';
    yield serializers.serialize(
      object.code,
      specifiedType: const FullType(String),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    FieldError object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required FieldErrorBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'field':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.field = valueDes;
          break;
        case r'code':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.code = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  FieldError deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = FieldErrorBuilder();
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


