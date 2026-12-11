//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:simpul_api/src/model/money.dart';
import 'package:simpul_api/src/model/account.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'account_group.g.dart';

/// AccountGroup
///
/// Properties:
/// * [institutionCode] 
/// * [institutionName] 
/// * [accounts] 
/// * [subtotals] - One Money per currency, Wallets only.
@BuiltValue()
abstract class AccountGroup implements Built<AccountGroup, AccountGroupBuilder> {
  @BuiltValueField(wireName: r'institutionCode')
  String? get institutionCode;

  @BuiltValueField(wireName: r'institutionName')
  String get institutionName;

  @BuiltValueField(wireName: r'accounts')
  BuiltList<Account> get accounts;

  /// One Money per currency, Wallets only.
  @BuiltValueField(wireName: r'subtotals')
  BuiltList<Money> get subtotals;

  AccountGroup._();

  factory AccountGroup([void updates(AccountGroupBuilder b)]) = _$AccountGroup;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(AccountGroupBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<AccountGroup> get serializer => _$AccountGroupSerializer();
}

class _$AccountGroupSerializer implements PrimitiveSerializer<AccountGroup> {
  @override
  final Iterable<Type> types = const [AccountGroup, _$AccountGroup];

  @override
  final String wireName = r'AccountGroup';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    AccountGroup object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'institutionCode';
    yield object.institutionCode == null ? null : serializers.serialize(
      object.institutionCode,
      specifiedType: const FullType.nullable(String),
    );
    yield r'institutionName';
    yield serializers.serialize(
      object.institutionName,
      specifiedType: const FullType(String),
    );
    yield r'accounts';
    yield serializers.serialize(
      object.accounts,
      specifiedType: const FullType(BuiltList, [FullType(Account)]),
    );
    yield r'subtotals';
    yield serializers.serialize(
      object.subtotals,
      specifiedType: const FullType(BuiltList, [FullType(Money)]),
    );
  }

  @override
  Object serialize(
    Serializers serializers,
    AccountGroup object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required AccountGroupBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'institutionCode':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.institutionCode = valueDes;
          break;
        case r'institutionName':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.institutionName = valueDes;
          break;
        case r'accounts':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(Account)]),
          ) as BuiltList<Account>;
          result.accounts.replace(valueDes);
          break;
        case r'subtotals':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(BuiltList, [FullType(Money)]),
          ) as BuiltList<Money>;
          result.subtotals.replace(valueDes);
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  AccountGroup deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = AccountGroupBuilder();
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


