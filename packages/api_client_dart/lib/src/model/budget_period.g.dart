// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'budget_period.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const BudgetPeriod _$NONE = const BudgetPeriod._('NONE');
const BudgetPeriod _$DAILY = const BudgetPeriod._('DAILY');
const BudgetPeriod _$WEEKLY = const BudgetPeriod._('WEEKLY');
const BudgetPeriod _$MONTHLY = const BudgetPeriod._('MONTHLY');

BudgetPeriod _$valueOf(String name) {
  switch (name) {
    case 'NONE':
      return _$NONE;
    case 'DAILY':
      return _$DAILY;
    case 'WEEKLY':
      return _$WEEKLY;
    case 'MONTHLY':
      return _$MONTHLY;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<BudgetPeriod> _$values =
    BuiltSet<BudgetPeriod>(const <BudgetPeriod>[
  _$NONE,
  _$DAILY,
  _$WEEKLY,
  _$MONTHLY,
]);

class _$BudgetPeriodMeta {
  const _$BudgetPeriodMeta();
  BudgetPeriod get NONE => _$NONE;
  BudgetPeriod get DAILY => _$DAILY;
  BudgetPeriod get WEEKLY => _$WEEKLY;
  BudgetPeriod get MONTHLY => _$MONTHLY;
  BudgetPeriod valueOf(String name) => _$valueOf(name);
  BuiltSet<BudgetPeriod> get values => _$values;
}

abstract class _$BudgetPeriodMixin {
  // ignore: non_constant_identifier_names
  _$BudgetPeriodMeta get BudgetPeriod => const _$BudgetPeriodMeta();
}

Serializer<BudgetPeriod> _$budgetPeriodSerializer = _$BudgetPeriodSerializer();

class _$BudgetPeriodSerializer implements PrimitiveSerializer<BudgetPeriod> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'NONE': 'NONE',
    'DAILY': 'DAILY',
    'WEEKLY': 'WEEKLY',
    'MONTHLY': 'MONTHLY',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'NONE': 'NONE',
    'DAILY': 'DAILY',
    'WEEKLY': 'WEEKLY',
    'MONTHLY': 'MONTHLY',
  };

  @override
  final Iterable<Type> types = const <Type>[BudgetPeriod];
  @override
  final String wireName = 'BudgetPeriod';

  @override
  Object serialize(Serializers serializers, BudgetPeriod object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  BudgetPeriod deserialize(Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      BudgetPeriod.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
