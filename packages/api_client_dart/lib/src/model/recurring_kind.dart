//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'recurring_kind.g.dart';

class RecurringKind extends EnumClass {

  @BuiltValueEnumConst(wireName: r'EXPENSE')
  static const RecurringKind EXPENSE = _$EXPENSE;
  @BuiltValueEnumConst(wireName: r'INCOME')
  static const RecurringKind INCOME = _$INCOME;

  static Serializer<RecurringKind> get serializer => _$recurringKindSerializer;

  const RecurringKind._(String name): super(name);

  static BuiltSet<RecurringKind> get values => _$values;
  static RecurringKind valueOf(String name) => _$valueOf(name);
}

/// Optionally, enum_class can generate a mixin to go with your enum for use
/// with Angular. It exposes your enum constants as getters. So, if you mix it
/// in to your Dart component class, the values become available to the
/// corresponding Angular template.
///
/// Trigger mixin generation by writing a line like this one next to your enum.
abstract class RecurringKindMixin = Object with _$RecurringKindMixin;

