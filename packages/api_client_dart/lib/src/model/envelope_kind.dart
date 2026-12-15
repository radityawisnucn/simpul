//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'envelope_kind.g.dart';

class EnvelopeKind extends EnumClass {

  @BuiltValueEnumConst(wireName: r'NEEDS')
  static const EnvelopeKind NEEDS = _$NEEDS;
  @BuiltValueEnumConst(wireName: r'WANTS')
  static const EnvelopeKind WANTS = _$WANTS;
  @BuiltValueEnumConst(wireName: r'SAVINGS')
  static const EnvelopeKind SAVINGS = _$SAVINGS;

  static Serializer<EnvelopeKind> get serializer => _$envelopeKindSerializer;

  const EnvelopeKind._(String name): super(name);

  static BuiltSet<EnvelopeKind> get values => _$values;
  static EnvelopeKind valueOf(String name) => _$valueOf(name);
}

/// Optionally, enum_class can generate a mixin to go with your enum for use
/// with Angular. It exposes your enum constants as getters. So, if you mix it
/// in to your Dart component class, the values become available to the
/// corresponding Angular template.
///
/// Trigger mixin generation by writing a line like this one next to your enum.
abstract class EnvelopeKindMixin = Object with _$EnvelopeKindMixin;

