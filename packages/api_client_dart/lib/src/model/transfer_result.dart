//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:simpul_api/src/model/transfer_result_balances.dart';
import 'package:simpul_api/src/model/journal.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'transfer_result.g.dart';

/// TransferResult
///
/// Properties:
/// * [journal] 
/// * [balances] 
/// * [warnings] 
/// * [referenceRate] - FX transfer only. The reference rate (IDR per USD) the implied rate in `journal.fxRate` was judged against; null when none is stored (no warning is computed then, BR-33) and on other journals.
@BuiltValue()
abstract class TransferResult implements Built<TransferResult, TransferResultBuilder> {
  @BuiltValueField(wireName: r'journal')
  Journal get journal;

  @BuiltValueField(wireName: r'balances')
  TransferResultBalances get balances;

  @BuiltValueField(wireName: r'warnings')
  BuiltList<TransferResultWarningsEnum> get warnings;
  // enum warningsEnum {  CELL_OVERSPENT,  FX_RATE_DEVIATION,  };

  /// FX transfer only. The reference rate (IDR per USD) the implied rate in `journal.fxRate` was judged against; null when none is stored (no warning is computed then, BR-33) and on other journals.
  @BuiltValueField(wireName: r'referenceRate')
  String? get referenceRate;

  TransferResult._();

  factory TransferResult([void updates(TransferResultBuilder b)]) = _$TransferResult;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(TransferResultBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<TransferResult> get serializer => _$TransferResultSerializer();
}

class _$TransferResultSerializer implements PrimitiveSerializer<TransferResult> {
  @override
  final Iterable<Type> types = const [TransferResult, _$TransferResult];

  @override
  final String wireName = r'TransferResult';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    TransferResult object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'journal';
    yield serializers.serialize(
      object.journal,
      specifiedType: const FullType(Journal),
    );
    yield r'balances';
    yield serializers.serialize(
      object.balances,
      specifiedType: const FullType(TransferResultBalances),
    );
    yield r'warnings';
    yield serializers.serialize(
      object.warnings,
      specifiedType: const FullType(BuiltList, [FullType(TransferResultWarningsEnum)]),
    );
    if (object.referenceRate != null) {
      yield r'referenceRate';
      yield serializers.serialize(
        object.referenceRate,
        specifiedType: const FullType.nullable(String),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    TransferResult object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required TransferResultBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'journal':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(Journal),
          ) as Journal;
          result.journal.replace(valueDes);
          break;
        case r'balances':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(TransferResultBalances),
          ) as TransferResultBalances;
          result.balances.replace(valueDes);
          break;
        case r'warnings':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(TransferResultWarningsEnum)]),
          ) as BuiltList<TransferResultWarningsEnum>;
          result.warnings.replace(valueDes);
          break;
        case r'referenceRate':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.referenceRate = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  TransferResult deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = TransferResultBuilder();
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


class TransferResultWarningsEnum extends EnumClass {

  @BuiltValueEnumConst(wireName: r'CELL_OVERSPENT')
  static const TransferResultWarningsEnum CELL_OVERSPENT = _$transferResultWarningsEnum_CELL_OVERSPENT;
  @BuiltValueEnumConst(wireName: r'FX_RATE_DEVIATION')
  static const TransferResultWarningsEnum FX_RATE_DEVIATION = _$transferResultWarningsEnum_FX_RATE_DEVIATION;

  static Serializer<TransferResultWarningsEnum> get serializer => _$transferResultWarningsEnumSerializer;

  const TransferResultWarningsEnum._(String name): super(name);

  static BuiltSet<TransferResultWarningsEnum> get values => _$transferResultWarningsEnumValues;
  static TransferResultWarningsEnum valueOf(String name) => _$transferResultWarningsEnumValueOf(name);
}

