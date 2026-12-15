//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:simpul_api/src/model/currency.dart';
import 'package:simpul_api/src/model/account_type.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'account_create.g.dart';

/// AccountCreate
///
/// Properties:
/// * [name] 
/// * [type] 
/// * [institutionCode] 
/// * [institutionName] 
/// * [currency] 
/// * [isBudgeted] 
/// * [parentAccountId] 
/// * [color] 
/// * [openingBalanceMinor] - Above zero posts an OPENING_BALANCE journal on the new account.
@BuiltValue()
abstract class AccountCreate implements Built<AccountCreate, AccountCreateBuilder> {
  @BuiltValueField(wireName: r'name')
  String get name;

  @BuiltValueField(wireName: r'type')
  AccountType? get type;
  // enum typeEnum {  BANK,  EWALLET,  CASH,  };

  @BuiltValueField(wireName: r'institutionCode')
  String? get institutionCode;

  @BuiltValueField(wireName: r'institutionName')
  String? get institutionName;

  @BuiltValueField(wireName: r'currency')
  Currency? get currency;
  // enum currencyEnum {  IDR,  USD,  };

  @BuiltValueField(wireName: r'isBudgeted')
  bool? get isBudgeted;

  @BuiltValueField(wireName: r'parentAccountId')
  String? get parentAccountId;

  @BuiltValueField(wireName: r'color')
  String? get color;

  /// Above zero posts an OPENING_BALANCE journal on the new account.
  @BuiltValueField(wireName: r'openingBalanceMinor')
  int? get openingBalanceMinor;

  AccountCreate._();

  factory AccountCreate([void updates(AccountCreateBuilder b)]) = _$AccountCreate;

  @BuiltValueHook(initializeBuilder: true)
  static void _defaults(AccountCreateBuilder b) => b;

  @BuiltValueSerializer(custom: true)
  static Serializer<AccountCreate> get serializer => _$AccountCreateSerializer();
}

class _$AccountCreateSerializer implements PrimitiveSerializer<AccountCreate> {
  @override
  final Iterable<Type> types = const [AccountCreate, _$AccountCreate];

  @override
  final String wireName = r'AccountCreate';

  Iterable<Object?> _serializeProperties(
    Serializers serializers,
    AccountCreate object, {
    FullType specifiedType = FullType.unspecified,
  }) sync* {
    yield r'name';
    yield serializers.serialize(
      object.name,
      specifiedType: const FullType(String),
    );
    if (object.type != null) {
      yield r'type';
      yield serializers.serialize(
        object.type,
        specifiedType: const FullType(AccountType),
      );
    }
    if (object.institutionCode != null) {
      yield r'institutionCode';
      yield serializers.serialize(
        object.institutionCode,
        specifiedType: const FullType(String),
      );
    }
    if (object.institutionName != null) {
      yield r'institutionName';
      yield serializers.serialize(
        object.institutionName,
        specifiedType: const FullType(String),
      );
    }
    if (object.currency != null) {
      yield r'currency';
      yield serializers.serialize(
        object.currency,
        specifiedType: const FullType(Currency),
      );
    }
    if (object.isBudgeted != null) {
      yield r'isBudgeted';
      yield serializers.serialize(
        object.isBudgeted,
        specifiedType: const FullType(bool),
      );
    }
    if (object.parentAccountId != null) {
      yield r'parentAccountId';
      yield serializers.serialize(
        object.parentAccountId,
        specifiedType: const FullType(String),
      );
    }
    if (object.color != null) {
      yield r'color';
      yield serializers.serialize(
        object.color,
        specifiedType: const FullType(String),
      );
    }
    if (object.openingBalanceMinor != null) {
      yield r'openingBalanceMinor';
      yield serializers.serialize(
        object.openingBalanceMinor,
        specifiedType: const FullType(int),
      );
    }
  }

  @override
  Object serialize(
    Serializers serializers,
    AccountCreate object, {
    FullType specifiedType = FullType.unspecified,
  }) {
    return _serializeProperties(serializers, object, specifiedType: specifiedType).toList();
  }

  void _deserializeProperties(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
    required List<Object?> serializedList,
    required AccountCreateBuilder result,
    required List<Object?> unhandled,
  }) {
    for (var i = 0; i < serializedList.length; i += 2) {
      final key = serializedList[i] as String;
      final value = serializedList[i + 1];
      switch (key) {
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
            specifiedType: const FullType.nullable(AccountType),
          ) as AccountType?;
          if (valueDes == null) continue;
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
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.institutionName = valueDes;
          break;
        case r'currency':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(Currency),
          ) as Currency?;
          if (valueDes == null) continue;
          result.currency = valueDes;
          break;
        case r'isBudgeted':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(bool),
          ) as bool?;
          if (valueDes == null) continue;
          result.isBudgeted = valueDes;
          break;
        case r'parentAccountId':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.parentAccountId = valueDes;
          break;
        case r'color':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(String),
          ) as String?;
          if (valueDes == null) continue;
          result.color = valueDes;
          break;
        case r'openingBalanceMinor':
          final valueDes = serializers.deserialize(
            value,
            specifiedType: const FullType.nullable(int),
          ) as int?;
          if (valueDes == null) continue;
          result.openingBalanceMinor = valueDes;
          break;
        default:
          unhandled.add(key);
          unhandled.add(value);
          break;
      }
    }
  }

  @override
  AccountCreate deserialize(
    Serializers serializers,
    Object serialized, {
    FullType specifiedType = FullType.unspecified,
  }) {
    final result = AccountCreateBuilder();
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


