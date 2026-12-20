//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:simpul_api/src/model/account_group.dart';
import 'package:simpul_api/src/model/fx_ref.dart';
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
/// * [grandTotal] - Every Wallet in the user's base currency (FR-ACC-02): each Wallet converted and rounded with BR-28, then summed (BR-32). Null when a conversion is needed and no reference rate exists; `fx` is then null too.
/// * [fx] - The rate behind `grandTotal`. Null when no conversion was needed (one currency) or no rate exists.
@BuiltValue()
abstract class AccountList implements Built<AccountList, AccountListBuilder> {
  @BuiltValueField(wireName: r'groups')
  BuiltList<AccountGroup> get groups;

  /// One Money per currency, Wallets only.
  @BuiltValueField(wireName: r'totals')
  BuiltList<Money> get totals;

  /// Every Wallet in the user's base currency (FR-ACC-02): each Wallet converted and rounded with BR-28, then summed (BR-32). Null when a conversion is needed and no reference rate exists; `fx` is then null too.
  @BuiltValueField(wireName: r'grandTotal')
  Money? get grandTotal;

  /// The rate behind `grandTotal`. Null when no conversion was needed (one currency) or no rate exists.
  @BuiltValueField(wireName: r'fx')
  FxRef? get fx;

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
    if (object.grandTotal != null) {
      yield r'grandTotal';
      yield serializers.serialize(
        object.grandTotal,
        specifiedType: const FullType.nullable(Money),
      );
    }
    if (object.fx != null) {
      yield r'fx';
      yield serializers.serialize(
        object.fx,
        specifiedType: const FullType.nullable(FxRef),
      );
    }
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
        case r'grandTotal':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(Money),
          ) as Money?;
          if (valueDes == null) continue;
          result.grandTotal.replace(valueDes);
          break;
        case r'fx':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(FxRef),
          ) as FxRef?;
          if (valueDes == null) continue;
          result.fx.replace(valueDes);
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


