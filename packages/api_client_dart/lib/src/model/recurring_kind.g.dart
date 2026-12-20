// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'recurring_kind.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const RecurringKind _$EXPENSE = const RecurringKind._('EXPENSE');
const RecurringKind _$INCOME = const RecurringKind._('INCOME');

RecurringKind _$valueOf(String name) {
  switch (name) {
    case 'EXPENSE':
      return _$EXPENSE;
    case 'INCOME':
      return _$INCOME;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<RecurringKind> _$values =
    BuiltSet<RecurringKind>(const <RecurringKind>[
  _$EXPENSE,
  _$INCOME,
]);

class _$RecurringKindMeta {
  const _$RecurringKindMeta();
  RecurringKind get EXPENSE => _$EXPENSE;
  RecurringKind get INCOME => _$INCOME;
  RecurringKind valueOf(String name) => _$valueOf(name);
  BuiltSet<RecurringKind> get values => _$values;
}

abstract class _$RecurringKindMixin {
  // ignore: non_constant_identifier_names
  _$RecurringKindMeta get RecurringKind => const _$RecurringKindMeta();
}

Serializer<RecurringKind> _$recurringKindSerializer =
    _$RecurringKindSerializer();

class _$RecurringKindSerializer implements PrimitiveSerializer<RecurringKind> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'EXPENSE': 'EXPENSE',
    'INCOME': 'INCOME',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'EXPENSE': 'EXPENSE',
    'INCOME': 'INCOME',
  };

  @override
  final Iterable<Type> types = const <Type>[RecurringKind];
  @override
  final String wireName = 'RecurringKind';

  @override
  Object serialize(Serializers serializers, RecurringKind object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  RecurringKind deserialize(Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      RecurringKind.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
