//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:simpul_api/src/model/currency.dart';
import 'package:simpul_api/src/model/account_cell.dart';
import 'package:simpul_api/src/model/money.dart';
import 'package:simpul_api/src/model/account_type.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'account.g.dart';

/// Account
///
/// Properties:
/// * [id] 
/// * [parentAccountId] 
/// * [name] 
/// * [type] 
/// * [institutionCode] 
/// * [institutionName] 
/// * [currency] 
/// * [isBudgeted] 
/// * [balance] 
/// * [color] 
/// * [cardDesign] - Name of the card art the user picked for a Wallet; null shows the default of its institution. Always null on a Pocket.
/// * [sortOrder] 
/// * [isArchived] 
/// * [version] 
/// * [createdAt] 
/// * [pockets] - Pockets of a Wallet, active only unless the list is asked with includeArchived; omitted on a Pocket and on a Wallet without Pockets.
/// * [cells] - Only on GET /accounts/{id}; envelope money in this account or Pocket.
@BuiltValue()
abstract class Account implements Built<Account, AccountBuilder> {
  @BuiltValueField(wireName: r'id')
  String get id;

  @BuiltValueField(wireName: r'parentAccountId')
  String? get parentAccountId;

  @BuiltValueField(wireName: r'name')
  String get name;

  @BuiltValueField(wireName: r'type')
  AccountType get type;
  // enum typeEnum {  BANK,  EWALLET,  CASH,  };

  @BuiltValueField(wireName: r'institutionCode')
  String? get institutionCode;

  @BuiltValueField(wireName: r'institutionName')
  String get institutionName;

  @BuiltValueField(wireName: r'currency')
  Currency get currency;
  // enum currencyEnum {  IDR,  USD,  };

  @BuiltValueField(wireName: r'isBudgeted')
  bool get isBudgeted;

  @BuiltValueField(wireName: r'balance')
  Money get balance;

  @BuiltValueField(wireName: r'color')
  String get color;

  /// Name of the card art the user picked for a Wallet; null shows the default of its institution. Always null on a Pocket.
  @BuiltValueField(wireName: r'cardDesign')
  String? get cardDesign;

  @BuiltValueField(wireName: r'sortOrder')
  int get sortOrder;

  @BuiltValueField(wireName: r'isArchived')
  bool get isArchived;

  @BuiltValueField(wireName: r'version')
  int get version;

  @BuiltValueField(wireName: r'createdAt')
  DateTime get createdAt;

  /// Pockets of a Wallet, active only unless the list is asked with includeArchived; omitted on a Pocket and on a Wallet without Pockets.
  @BuiltValueField(wireName: r'pockets')
  BuiltList<Account>? get pockets;

  /// Only on GET /accounts/{id}; envelope money in this account or Pocket.
  @BuiltValueField(wireName: r'cells')
  BuiltList<AccountCell>? get cells;

  Account._();

  factory Account([void updates(AccountBuilder b)]) = _$Account;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(AccountBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<Account> get serializer => _$AccountSerializer();
}

class _$AccountSerializer implements PrimitiveSerializer<Account> {
  @override
  final Iterable<Type> types = const [Account, _$Account];

  @override
  final String wireName = r'Account';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    Account object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'id';
    yield serializers.serialize(
      object.id,
      specifiedType: const FullType(String),
    );
    yield r'parentAccountId';
    yield object.parentAccountId == null ? null : serializers.serialize(
      object.parentAccountId,
      specifiedType: const FullType.nullable(String),
    );
    yield r'name';
    yield serializers.serialize(
      object.name,
      specifiedType: const FullType(String),
    );
    yield r'type';
    yield serializers.serialize(
      object.type,
      specifiedType: const FullType(AccountType),
    );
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
    yield r'currency';
    yield serializers.serialize(
      object.currency,
      specifiedType: const FullType(Currency),
    );
    yield r'isBudgeted';
    yield serializers.serialize(
      object.isBudgeted,
      specifiedType: const FullType(bool),
    );
    yield r'balance';
    yield serializers.serialize(
      object.balance,
      specifiedType: const FullType(Money),
    );
    yield r'color';
    yield serializers.serialize(
      object.color,
      specifiedType: const FullType(String),
    );
    yield r'cardDesign';
    yield object.cardDesign == null ? null : serializers.serialize(
      object.cardDesign,
      specifiedType: const FullType.nullable(String),
    );
    yield r'sortOrder';
    yield serializers.serialize(
      object.sortOrder,
      specifiedType: const FullType(int),
    );
    yield r'isArchived';
    yield serializers.serialize(
      object.isArchived,
      specifiedType: const FullType(bool),
    );
    yield r'version';
    yield serializers.serialize(
      object.version,
      specifiedType: const FullType(int),
    );
    yield r'createdAt';
    yield serializers.serialize(
      object.createdAt,
      specifiedType: const FullType(DateTime),
    );
    if (object.pockets != null) {
      yield r'pockets';
      yield serializers.serialize(
        object.pockets,
        specifiedType: const FullType(BuiltList, [FullType(Account)]),
      );
    }
    if (object.cells != null) {
      yield r'cells';
      yield serializers.serialize(
        object.cells,
        specifiedType: const FullType(BuiltList, [FullType(AccountCell)]),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    Account object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required AccountBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
        case r'id':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.id = valueDes;
          break;
        case r'parentAccountId':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.parentAccountId = valueDes;
          break;
        case r'name':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.name = valueDes;
          break;
        case r'type':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(AccountType),
          ) as AccountType;
          result.type = valueDes;
          break;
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
        case r'currency':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(Currency),
          ) as Currency;
          result.currency = valueDes;
          break;
        case r'isBudgeted':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(bool),
          ) as bool;
          result.isBudgeted = valueDes;
          break;
        case r'balance':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(Money),
          ) as Money;
          result.balance.replace(valueDes);
          break;
        case r'color':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(String),
          ) as String;
          result.color = valueDes;
          break;
        case r'cardDesign':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.cardDesign = valueDes;
          break;
        case r'sortOrder':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.sortOrder = valueDes;
          break;
        case r'isArchived':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(bool),
          ) as bool;
          result.isArchived = valueDes;
          break;
        case r'version':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(int),
          ) as int;
          result.version = valueDes;
          break;
        case r'createdAt':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType(DateTime),
          ) as DateTime;
          result.createdAt = valueDes;
          break;
        case r'pockets':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(BuiltList, [FullType(Account)]),
          ) as BuiltList<Account>?;
          if (valueDes == null) continue;
          result.pockets.replace(valueDes);
          break;
        case r'cells':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(BuiltList, [FullType(AccountCell)]),
          ) as BuiltList<AccountCell>?;
          if (valueDes == null) continue;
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
  Account deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = AccountBuilder();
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


