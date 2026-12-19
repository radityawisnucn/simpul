//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//

// ignore_for_file: unused_element
import 'package:built_collection/built_collection.dart';
import 'package:built_value/built_value.dart';
import 'package:built_value/serializer.dart';

part 'recurring_cycle.g.dart';

class RecurringCycle extends EnumClass {

  @BuiltValueEnumConst(wireName: r'WEEKLY')
  static const RecurringCycle WEEKLY = _$WEEKLY;
  @BuiltValueEnumConst(wireName: r'BIWEEKLY')
  static const RecurringCycle BIWEEKLY = _$BIWEEKLY;
  @BuiltValueEnumConst(wireName: r'MONTHLY')
  static const RecurringCycle MONTHLY = _$MONTHLY;
  @BuiltValueEnumConst(wireName: r'QUARTERLY')
  static const RecurringCycle QUARTERLY = _$QUARTERLY;
  @BuiltValueEnumConst(wireName: r'YEARLY')
  static const RecurringCycle YEARLY = _$YEARLY;

  static Serializer<RecurringCycle> get serializer => _$recurringCycleSerializer;

  const RecurringCycle._(String name): super(name);

  static BuiltSet<RecurringCycle> get values => _$values;
  static RecurringCycle valueOf(String name) => _$valueOf(name);
}

/// Optionally, enum_class can generate a mixin to go with your enum for use
/// with Angular. It exposes your enum constants as getters. So, if you mix it
/// in to your Dart component class, the values become available to the
/// corresponding Angular template.
///
/// Trigger mixin generation by writing a line like this one next to your enum.
abstract class RecurringCycleMixin = Object with _$RecurringCycleMixin;

