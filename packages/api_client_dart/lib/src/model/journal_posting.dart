//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:simpul_api/src/model/currency.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'journal_posting.g.dart';

/// JournalPosting
///
/// Properties:
/// * [accountId] 
/// * [envelopeId] 
/// * [amountMinor] - Signed.
/// * [currency] 
@BuiltValue()
abstract class JournalPosting implements Built<JournalPosting, JournalPostingBuilder> {
  @BuiltValueField(wireName: r'accountId')
  String get accountId;

  @BuiltValueField(wireName: r'envelopeId')
  String? get envelopeId;

  /// Signed.
  @BuiltValueField(wireName: r'amountMinor')
  int get amountMinor;

  @BuiltValueField(wireName: r'currency')
  Currency get currency;
  // enum currencyEnum {  IDR,  USD,  };

  JournalPosting._();

  factory JournalPosting([void updates(JournalPostingBuilder b)]) = _$JournalPosting;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(JournalPostingBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<JournalPosting> get serializer => _$JournalPostingSerializer();
}

class _$JournalPostingSerializer implements PrimitiveSerializer<JournalPosting> {
  @override
  final Iterable<Type> types = const [JournalPosting, _$JournalPosting];

  @override
  final String wireName = r'JournalPosting';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    JournalPosting object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'accountId';
    yield serializers.serialize(
      object.accountId,
      specifiedType: const FullType(String),
    );
    yield r'envelopeId';
    yield object.envelopeId == null ? null : serializers.serialize(
      object.envelopeId,
      specifiedType: const FullType.nullable(String),
    );
    yield r'amountMinor';
    yield serializers.serialize(
      object.amountMinor,
      specifiedType: const FullType(int),
    );
    yield r'currency';
    yield serializers.serialize(
      object.currency,
      specifiedType: const FullType(Currency),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    JournalPosting object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required JournalPostingBuilder result,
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
        case r'currency':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(Currency),
          ) as Currency;
          result.currency = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  JournalPosting deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = JournalPostingBuilder();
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


