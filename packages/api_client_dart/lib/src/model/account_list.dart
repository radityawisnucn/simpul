//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:simpul_api/src/model/account_group.dart';
import 'package:built_collection/built_collection.dart';
import 'package:simpul_api/src/model/money.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'account_list.g.dart';

/// AccountList
///
/// Properties:
/// * [groups] 
/// * [totals] - One Money per currency, Wallets only.
@BuiltValue()
abstract class AccountList implements Built<AccountList, AccountListBuilder> {
  @BuiltValueField(wireName: r'groups')
  BuiltList<AccountGroup> get groups;

  /// One Money per currency, Wallets only.
  @BuiltValueField(wireName: r'totals')
  BuiltList<Money> get totals;

  AccountList._();

  factory AccountList([void updates(AccountListBuilder b)]) = _$AccountList;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(AccountListBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<AccountList> get serializer => _$AccountListSerializer();
}

class _$AccountListSerializer implements PrimitiveSerializer<AccountList> {
  @override
  final Iterable<Type> types = const [AccountList, _$AccountList];

  @override
  final String wireName = r'AccountList';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    AccountList object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'groups';
    yield serializers.serialize(
      object.groups,
      specifiedType: const FullType(BuiltList, [FullType(AccountGroup)]),
    );
    yield r'totals';
    yield serializers.serialize(
      object.totals,
      specifiedType: const FullType(BuiltList, [FullType(Money)]),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    AccountList object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required AccountListBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'groups':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(AccountGroup)]),
          ) as BuiltList<AccountGroup>;
          result.groups.replace(valueDes);
          break;
        case r'totals':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(Money)]),
          ) as BuiltList<Money>;
          result.totals.replace(valueDes);
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  AccountList deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = AccountListBuilder();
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


