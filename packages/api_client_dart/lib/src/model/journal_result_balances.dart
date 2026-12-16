//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:simpul_api/src/model/cell_balance.dart';
import 'package:simpul_api/src/model/account_balance.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'journal_result_balances.g.dart';

/// The cell is absent on a tracking account.
///
/// Properties:
/// * [account] 
/// * [cell] 
@BuiltValue()
abstract class JournalResultBalances implements Built<JournalResultBalances, JournalResultBalancesBuilder> {
  @BuiltValueField(wireName: r'account')
  AccountBalance get account;

  @BuiltValueField(wireName: r'cell')
  CellBalance? get cell;

  JournalResultBalances._();

  factory JournalResultBalances([void updates(JournalResultBalancesBuilder b)]) = _$JournalResultBalances;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(JournalResultBalancesBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<JournalResultBalances> get serializer => _$JournalResultBalancesSerializer();
}

class _$JournalResultBalancesSerializer implements PrimitiveSerializer<JournalResultBalances> {
  @override
  final Iterable<Type> types = const [JournalResultBalances, _$JournalResultBalances];

  @override
  final String wireName = r'JournalResultBalances';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    JournalResultBalances object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'account';
    yield serializers.serialize(
      object.account,
      specifiedType: const FullType(AccountBalance),
    );
    if (object.cell != null) {
      yield r'cell';
      yield serializers.serialize(
        object.cell,
        specifiedType: const FullType(CellBalance),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    JournalResultBalances object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required JournalResultBalancesBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'account':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(AccountBalance),
          ) as AccountBalance;
          result.account.replace(valueDes);
          break;
        case r'cell':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(CellBalance),
          ) as CellBalance?;
          if (valueDes == null) continue;
          result.cell.replace(valueDes);
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  JournalResultBalances deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = JournalResultBalancesBuilder();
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


