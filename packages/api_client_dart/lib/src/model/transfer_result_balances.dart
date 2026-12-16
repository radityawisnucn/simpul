//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:simpul_api/src/model/cell_balance.dart';
import 'package:simpul_api/src/model/account_balance.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'transfer_result_balances.g.dart';

/// Cells are empty when both accounts are tracking.
///
/// Properties:
/// * [accounts] 
/// * [cells] 
@BuiltValue()
abstract class TransferResultBalances implements Built<TransferResultBalances, TransferResultBalancesBuilder> {
  @BuiltValueField(wireName: r'accounts')
  BuiltList<AccountBalance> get accounts;

  @BuiltValueField(wireName: r'cells')
  BuiltList<CellBalance> get cells;

  TransferResultBalances._();

  factory TransferResultBalances([void updates(TransferResultBalancesBuilder b)]) = _$TransferResultBalances;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(TransferResultBalancesBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<TransferResultBalances> get serializer => _$TransferResultBalancesSerializer();
}

class _$TransferResultBalancesSerializer implements PrimitiveSerializer<TransferResultBalances> {
  @override
  final Iterable<Type> types = const [TransferResultBalances, _$TransferResultBalances];

  @override
  final String wireName = r'TransferResultBalances';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    TransferResultBalances object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'accounts';
    yield serializers.serialize(
      object.accounts,
      specifiedType: const FullType(BuiltList, [FullType(AccountBalance)]),
    );
    yield r'cells';
    yield serializers.serialize(
      object.cells,
      specifiedType: const FullType(BuiltList, [FullType(CellBalance)]),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    TransferResultBalances object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required TransferResultBalancesBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'accounts':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(AccountBalance)]),
          ) as BuiltList<AccountBalance>;
          result.accounts.replace(valueDes);
          break;
        case r'cells':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(CellBalance)]),
          ) as BuiltList<CellBalance>;
          result.cells.replace(valueDes);
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  TransferResultBalances deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = TransferResultBalancesBuilder();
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


