// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'envelope_kind.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const EnvelopeKind _$NEEDS = const EnvelopeKind._('NEEDS');
const EnvelopeKind _$WANTS = const EnvelopeKind._('WANTS');
const EnvelopeKind _$SAVINGS = const EnvelopeKind._('SAVINGS');

EnvelopeKind _$valueOf(String name) {
  switch (name) {
    case 'NEEDS':
      return _$NEEDS;
    case 'WANTS':
      return _$WANTS;
    case 'SAVINGS':
      return _$SAVINGS;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<EnvelopeKind> _$values =
    BuiltSet<EnvelopeKind>(const <EnvelopeKind>[
  _$NEEDS,
  _$WANTS,
  _$SAVINGS,
]);

class _$EnvelopeKindMeta {
  const _$EnvelopeKindMeta();
  EnvelopeKind get NEEDS => _$NEEDS;
  EnvelopeKind get WANTS => _$WANTS;
  EnvelopeKind get SAVINGS => _$SAVINGS;
  EnvelopeKind valueOf(String name) => _$valueOf(name);
  BuiltSet<EnvelopeKind> get values => _$values;
}

abstract class _$EnvelopeKindMixin {
  // ignore: non_constant_identifier_names
  _$EnvelopeKindMeta get EnvelopeKind => const _$EnvelopeKindMeta();
}

Serializer<EnvelopeKind> _$envelopeKindSerializer = _$EnvelopeKindSerializer();

class _$EnvelopeKindSerializer implements PrimitiveSerializer<EnvelopeKind> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'NEEDS': 'NEEDS',
    'WANTS': 'WANTS',
    'SAVINGS': 'SAVINGS',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'NEEDS': 'NEEDS',
    'WANTS': 'WANTS',
    'SAVINGS': 'SAVINGS',
  };

  @override
  final Iterable<Type> types = const <Type>[EnvelopeKind];
  @override
  final String wireName = 'EnvelopeKind';

  @override
  Object serialize(Serializers serializers, EnvelopeKind object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  EnvelopeKind deserialize(Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      EnvelopeKind.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
