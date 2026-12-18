// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'recurring_cycle.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const RecurringCycle _$WEEKLY = const RecurringCycle._('WEEKLY');
const RecurringCycle _$BIWEEKLY = const RecurringCycle._('BIWEEKLY');
const RecurringCycle _$MONTHLY = const RecurringCycle._('MONTHLY');
const RecurringCycle _$QUARTERLY = const RecurringCycle._('QUARTERLY');
const RecurringCycle _$YEARLY = const RecurringCycle._('YEARLY');

RecurringCycle _$valueOf(String name) {
  switch (name) {
    case 'WEEKLY':
      return _$WEEKLY;
    case 'BIWEEKLY':
      return _$BIWEEKLY;
    case 'MONTHLY':
      return _$MONTHLY;
    case 'QUARTERLY':
      return _$QUARTERLY;
    case 'YEARLY':
      return _$YEARLY;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<RecurringCycle> _$values =
    BuiltSet<RecurringCycle>(const <RecurringCycle>[
  _$WEEKLY,
  _$BIWEEKLY,
  _$MONTHLY,
  _$QUARTERLY,
  _$YEARLY,
]);

class _$RecurringCycleMeta {
  const _$RecurringCycleMeta();
  RecurringCycle get WEEKLY => _$WEEKLY;
  RecurringCycle get BIWEEKLY => _$BIWEEKLY;
  RecurringCycle get MONTHLY => _$MONTHLY;
  RecurringCycle get QUARTERLY => _$QUARTERLY;
  RecurringCycle get YEARLY => _$YEARLY;
  RecurringCycle valueOf(String name) => _$valueOf(name);
  BuiltSet<RecurringCycle> get values => _$values;
}

abstract class _$RecurringCycleMixin {
  // ignore: non_constant_identifier_names
  _$RecurringCycleMeta get RecurringCycle => const _$RecurringCycleMeta();
}

Serializer<RecurringCycle> _$recurringCycleSerializer =
    _$RecurringCycleSerializer();

class _$RecurringCycleSerializer
    implements PrimitiveSerializer<RecurringCycle> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'WEEKLY': 'WEEKLY',
    'BIWEEKLY': 'BIWEEKLY',
    'MONTHLY': 'MONTHLY',
    'QUARTERLY': 'QUARTERLY',
    'YEARLY': 'YEARLY',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'WEEKLY': 'WEEKLY',
    'BIWEEKLY': 'BIWEEKLY',
    'MONTHLY': 'MONTHLY',
    'QUARTERLY': 'QUARTERLY',
    'YEARLY': 'YEARLY',
  };

  @override
  final Iterable<Type> types = const <Type>[RecurringCycle];
  @override
  final String wireName = 'RecurringCycle';

  @override
  Object serialize(Serializers serializers, RecurringCycle object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  RecurringCycle deserialize(Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      RecurringCycle.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
