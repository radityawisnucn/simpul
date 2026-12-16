//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:simpul_api/src/model/money.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'envelope_cell.g.dart';

/// EnvelopeCell
///
/// Properties:
/// * [accountId] 
/// * [balance] 
@BuiltValue()
abstract class EnvelopeCell implements Built<EnvelopeCell, EnvelopeCellBuilder> {
  @BuiltValueField(wireName: r'accountId')
  String get accountId;

  @BuiltValueField(wireName: r'balance')
  Money get balance;

  EnvelopeCell._();

  factory EnvelopeCell([void updates(EnvelopeCellBuilder b)]) = _$EnvelopeCell;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(EnvelopeCellBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<EnvelopeCell> get serializer => _$EnvelopeCellSerializer();
}

class _$EnvelopeCellSerializer implements PrimitiveSerializer<EnvelopeCell> {
  @override
  final Iterable<Type> types = const [EnvelopeCell, _$EnvelopeCell];

  @override
  final String wireName = r'EnvelopeCell';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    EnvelopeCell object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'accountId';
    yield serializers.serialize(
      object.accountId,
      specifiedType: const FullType(String),
    );
    yield r'balance';
    yield serializers.serialize(
      object.balance,
      specifiedType: const FullType(Money),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    EnvelopeCell object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required EnvelopeCellBuilder result,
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
        case r'balance':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(Money),
          ) as Money;
          result.balance.replace(valueDes);
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  EnvelopeCell deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = EnvelopeCellBuilder();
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


