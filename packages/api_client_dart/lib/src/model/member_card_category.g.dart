// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'member_card_category.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const MemberCardCategory _$SHOPPING = const MemberCardCategory._('SHOPPING');
const MemberCardCategory _$FOOD = const MemberCardCategory._('FOOD');
const MemberCardCategory _$SPORT = const MemberCardCategory._('SPORT');
const MemberCardCategory _$FUN = const MemberCardCategory._('FUN');
const MemberCardCategory _$TRAVEL = const MemberCardCategory._('TRAVEL');
const MemberCardCategory _$OTHER = const MemberCardCategory._('OTHER');

MemberCardCategory _$valueOf(String name) {
  switch (name) {
    case 'SHOPPING':
      return _$SHOPPING;
    case 'FOOD':
      return _$FOOD;
    case 'SPORT':
      return _$SPORT;
    case 'FUN':
      return _$FUN;
    case 'TRAVEL':
      return _$TRAVEL;
    case 'OTHER':
      return _$OTHER;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<MemberCardCategory> _$values =
    BuiltSet<MemberCardCategory>(const <MemberCardCategory>[
  _$SHOPPING,
  _$FOOD,
  _$SPORT,
  _$FUN,
  _$TRAVEL,
  _$OTHER,
]);

class _$MemberCardCategoryMeta {
  const _$MemberCardCategoryMeta();
  MemberCardCategory get SHOPPING => _$SHOPPING;
  MemberCardCategory get FOOD => _$FOOD;
  MemberCardCategory get SPORT => _$SPORT;
  MemberCardCategory get FUN => _$FUN;
  MemberCardCategory get TRAVEL => _$TRAVEL;
  MemberCardCategory get OTHER => _$OTHER;
  MemberCardCategory valueOf(String name) => _$valueOf(name);
  BuiltSet<MemberCardCategory> get values => _$values;
}

abstract class _$MemberCardCategoryMixin {
  // ignore: non_constant_identifier_names
  _$MemberCardCategoryMeta get MemberCardCategory =>
      const _$MemberCardCategoryMeta();
}

Serializer<MemberCardCategory> _$memberCardCategorySerializer =
    _$MemberCardCategorySerializer();

class _$MemberCardCategorySerializer
    implements PrimitiveSerializer<MemberCardCategory> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'SHOPPING': 'SHOPPING',
    'FOOD': 'FOOD',
    'SPORT': 'SPORT',
    'FUN': 'FUN',
    'TRAVEL': 'TRAVEL',
    'OTHER': 'OTHER',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'SHOPPING': 'SHOPPING',
    'FOOD': 'FOOD',
    'SPORT': 'SPORT',
    'FUN': 'FUN',
    'TRAVEL': 'TRAVEL',
    'OTHER': 'OTHER',
  };

  @override
  final Iterable<Type> types = const <Type>[MemberCardCategory];
  @override
  final String wireName = 'MemberCardCategory';

  @override
  Object serialize(Serializers serializers, MemberCardCategory object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  MemberCardCategory deserialize(Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      MemberCardCategory.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
