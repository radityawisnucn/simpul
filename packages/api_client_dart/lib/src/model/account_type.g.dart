// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'account_type.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const AccountType _$BANK = const AccountType._('BANK');
const AccountType _$EWALLET = const AccountType._('EWALLET');
const AccountType _$CASH = const AccountType._('CASH');

AccountType _$valueOf(String name) {
  switch (name) {
    case 'BANK':
      return _$BANK;
    case 'EWALLET':
      return _$EWALLET;
    case 'CASH':
      return _$CASH;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<AccountType> _$values =
    BuiltSet<AccountType>(const <AccountType>[
  _$BANK,
  _$EWALLET,
  _$CASH,
]);

class _$AccountTypeMeta {
  const _$AccountTypeMeta();
  AccountType get BANK => _$BANK;
  AccountType get EWALLET => _$EWALLET;
  AccountType get CASH => _$CASH;
  AccountType valueOf(String name) => _$valueOf(name);
  BuiltSet<AccountType> get values => _$values;
}

abstract class _$AccountTypeMixin {
  // ignore: non_constant_identifier_names
  _$AccountTypeMeta get AccountType => const _$AccountTypeMeta();
}

Serializer<AccountType> _$accountTypeSerializer = _$AccountTypeSerializer();

class _$AccountTypeSerializer implements PrimitiveSerializer<AccountType> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'BANK': 'BANK',
    'EWALLET': 'EWALLET',
    'CASH': 'CASH',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'BANK': 'BANK',
    'EWALLET': 'EWALLET',
    'CASH': 'CASH',
  };

  @override
  final Iterable<Type> types = const <Type>[AccountType];
  @override
  final String wireName = 'AccountType';

  @override
  Object serialize(Serializers serializers, AccountType object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  AccountType deserialize(Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      AccountType.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
