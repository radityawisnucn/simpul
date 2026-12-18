//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'member_card_format.g.dart';

class MemberCardFormat extends EnumClass {

  @BuiltValueEnumConst(wireName: r'QR')
  static const MemberCardFormat QR = _$QR;
  @BuiltValueEnumConst(wireName: r'CODE128')
  static const MemberCardFormat CODE128 = _$CODE128;
  @BuiltValueEnumConst(wireName: r'EAN13')
  static const MemberCardFormat EAN13 = _$EAN13;
  @BuiltValueEnumConst(wireName: r'CODE39')
  static const MemberCardFormat CODE39 = _$CODE39;

  static Serializer<MemberCardFormat> get serializer => _$memberCardFormatSerializer;

  const MemberCardFormat._(String name): super(name);

  static BuiltSet<MemberCardFormat> get values => _$values;
  static MemberCardFormat valueOf(String name) => _$valueOf(name);
}

/// Optionally, enum_class can generate a mixin to go with your enum for use
/// with Angular. It exposes your enum constants as getters. So, if you mix it
/// in to your Dart component class, the values become available to the
/// corresponding Angular template.
///
/// Trigger mixin generation by writing a line like this one next to your enum.
abstract class MemberCardFormatMixin = Object with _$MemberCardFormatMixin;

