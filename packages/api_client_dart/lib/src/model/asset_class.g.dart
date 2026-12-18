// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'asset_class.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const AssetClass _$STOCK = const AssetClass._('STOCK');
const AssetClass _$CRYPTO = const AssetClass._('CRYPTO');
const AssetClass _$MUTUAL_FUND = const AssetClass._('MUTUAL_FUND');
const AssetClass _$GOLD = const AssetClass._('GOLD');
const AssetClass _$DEPOSIT = const AssetClass._('DEPOSIT');
const AssetClass _$DEBT = const AssetClass._('DEBT');

AssetClass _$valueOf(String name) {
  switch (name) {
    case 'STOCK':
      return _$STOCK;
    case 'CRYPTO':
      return _$CRYPTO;
    case 'MUTUAL_FUND':
      return _$MUTUAL_FUND;
    case 'GOLD':
      return _$GOLD;
    case 'DEPOSIT':
      return _$DEPOSIT;
    case 'DEBT':
      return _$DEBT;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<AssetClass> _$values = BuiltSet<AssetClass>(const <AssetClass>[
  _$STOCK,
  _$CRYPTO,
  _$MUTUAL_FUND,
  _$GOLD,
  _$DEPOSIT,
  _$DEBT,
]);

class _$AssetClassMeta {
  const _$AssetClassMeta();
  AssetClass get STOCK => _$STOCK;
  AssetClass get CRYPTO => _$CRYPTO;
  AssetClass get MUTUAL_FUND => _$MUTUAL_FUND;
  AssetClass get GOLD => _$GOLD;
  AssetClass get DEPOSIT => _$DEPOSIT;
  AssetClass get DEBT => _$DEBT;
  AssetClass valueOf(String name) => _$valueOf(name);
  BuiltSet<AssetClass> get values => _$values;
}

abstract class _$AssetClassMixin {
  // ignore: non_constant_identifier_names
  _$AssetClassMeta get AssetClass => const _$AssetClassMeta();
}

Serializer<AssetClass> _$assetClassSerializer = _$AssetClassSerializer();

class _$AssetClassSerializer implements PrimitiveSerializer<AssetClass> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'STOCK': 'STOCK',
    'CRYPTO': 'CRYPTO',
    'MUTUAL_FUND': 'MUTUAL_FUND',
    'GOLD': 'GOLD',
    'DEPOSIT': 'DEPOSIT',
    'DEBT': 'DEBT',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'STOCK': 'STOCK',
    'CRYPTO': 'CRYPTO',
    'MUTUAL_FUND': 'MUTUAL_FUND',
    'GOLD': 'GOLD',
    'DEPOSIT': 'DEPOSIT',
    'DEBT': 'DEBT',
  };

  @override
  final Iterable<Type> types = const <Type>[AssetClass];
  @override
  final String wireName = 'AssetClass';

  @override
  Object serialize(Serializers serializers, AssetClass object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  AssetClass deserialize(Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      AssetClass.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
