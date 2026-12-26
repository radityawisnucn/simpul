//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'member_card_category.g.dart';

/// What a card is for; OTHER when not given.
class MemberCardCategory extends EnumClass {

  @BuiltValueEnumConst(wireName: r'SHOPPING')
  static const MemberCardCategory SHOPPING = _$SHOPPING;
  @BuiltValueEnumConst(wireName: r'FOOD')
  static const MemberCardCategory FOOD = _$FOOD;
  @BuiltValueEnumConst(wireName: r'SPORT')
  static const MemberCardCategory SPORT = _$SPORT;
  @BuiltValueEnumConst(wireName: r'FUN')
  static const MemberCardCategory FUN = _$FUN;
  @BuiltValueEnumConst(wireName: r'TRAVEL')
  static const MemberCardCategory TRAVEL = _$TRAVEL;
  @BuiltValueEnumConst(wireName: r'OTHER')
  static const MemberCardCategory OTHER = _$OTHER;

  static Serializer<MemberCardCategory> get serializer => _$memberCardCategorySerializer;

  const MemberCardCategory._(String name): super(name);

  static BuiltSet<MemberCardCategory> get values => _$values;
  static MemberCardCategory valueOf(String name) => _$valueOf(name);
}

/// Optionally, enum_class can generate a mixin to go with your enum for use
/// with Angular. It exposes your enum constants as getters. So, if you mix it
/// in to your Dart component class, the values become available to the
/// corresponding Angular template.
///
/// Trigger mixin generation by writing a line like this one next to your enum.
abstract class MemberCardCategoryMixin = Object with _$MemberCardCategoryMixin;

