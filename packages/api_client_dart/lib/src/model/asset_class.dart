//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'asset_class.g.dart';

class AssetClass extends EnumClass {

  @BuiltValueEnumConst(wireName: r'STOCK')
  static const AssetClass STOCK = _$STOCK;
  @BuiltValueEnumConst(wireName: r'CRYPTO')
  static const AssetClass CRYPTO = _$CRYPTO;
  @BuiltValueEnumConst(wireName: r'MUTUAL_FUND')
  static const AssetClass MUTUAL_FUND = _$MUTUAL_FUND;
  @BuiltValueEnumConst(wireName: r'GOLD')
  static const AssetClass GOLD = _$GOLD;
  @BuiltValueEnumConst(wireName: r'DEPOSIT')
  static const AssetClass DEPOSIT = _$DEPOSIT;
  @BuiltValueEnumConst(wireName: r'DEBT')
  static const AssetClass DEBT = _$DEBT;

  static Serializer<AssetClass> get serializer => _$assetClassSerializer;

  const AssetClass._(String name): super(name);

  static BuiltSet<AssetClass> get values => _$values;
  static AssetClass valueOf(String name) => _$valueOf(name);
}

/// Optionally, enum_class can generate a mixin to go with your enum for use
/// with Angular. It exposes your enum constants as getters. So, if you mix it
/// in to your Dart component class, the values become available to the
/// corresponding Angular template.
///
/// Trigger mixin generation by writing a line like this one next to your enum.
abstract class AssetClassMixin = Object with _$AssetClassMixin;

