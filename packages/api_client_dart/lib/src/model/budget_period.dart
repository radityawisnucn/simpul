//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'budget_period.g.dart';

class BudgetPeriod extends EnumClass {

  @BuiltValueEnumConst(wireName: r'NONE')
  static const BudgetPeriod NONE = _$NONE;
  @BuiltValueEnumConst(wireName: r'DAILY')
  static const BudgetPeriod DAILY = _$DAILY;
  @BuiltValueEnumConst(wireName: r'WEEKLY')
  static const BudgetPeriod WEEKLY = _$WEEKLY;
  @BuiltValueEnumConst(wireName: r'MONTHLY')
  static const BudgetPeriod MONTHLY = _$MONTHLY;

  static Serializer<BudgetPeriod> get serializer => _$budgetPeriodSerializer;

  const BudgetPeriod._(String name): super(name);

  static BuiltSet<BudgetPeriod> get values => _$values;
  static BudgetPeriod valueOf(String name) => _$valueOf(name);
}

/// Optionally, enum_class can generate a mixin to go with your enum for use
/// with Angular. It exposes your enum constants as getters. So, if you mix it
/// in to your Dart component class, the values become available to the
/// corresponding Angular template.
///
/// Trigger mixin generation by writing a line like this one next to your enum.
abstract class BudgetPeriodMixin = Object with _$BudgetPeriodMixin;

