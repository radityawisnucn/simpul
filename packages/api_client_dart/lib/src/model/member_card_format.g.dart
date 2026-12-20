// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'member_card_format.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const MemberCardFormat _$QR = const MemberCardFormat._('QR');
const MemberCardFormat _$CODE128 = const MemberCardFormat._('CODE128');
const MemberCardFormat _$EAN13 = const MemberCardFormat._('EAN13');
const MemberCardFormat _$CODE39 = const MemberCardFormat._('CODE39');

MemberCardFormat _$valueOf(String name) {
  switch (name) {
    case 'QR':
      return _$QR;
    case 'CODE128':
      return _$CODE128;
    case 'EAN13':
      return _$EAN13;
    case 'CODE39':
      return _$CODE39;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<MemberCardFormat> _$values =
    BuiltSet<MemberCardFormat>(const <MemberCardFormat>[
  _$QR,
  _$CODE128,
  _$EAN13,
  _$CODE39,
]);

class _$MemberCardFormatMeta {
  const _$MemberCardFormatMeta();
  MemberCardFormat get QR => _$QR;
  MemberCardFormat get CODE128 => _$CODE128;
  MemberCardFormat get EAN13 => _$EAN13;
  MemberCardFormat get CODE39 => _$CODE39;
  MemberCardFormat valueOf(String name) => _$valueOf(name);
  BuiltSet<MemberCardFormat> get values => _$values;
}

abstract class _$MemberCardFormatMixin {
  // ignore: non_constant_identifier_names
  _$MemberCardFormatMeta get MemberCardFormat => const _$MemberCardFormatMeta();
}

Serializer<MemberCardFormat> _$memberCardFormatSerializer =
    _$MemberCardFormatSerializer();

class _$MemberCardFormatSerializer
    implements PrimitiveSerializer<MemberCardFormat> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'QR': 'QR',
    'CODE128': 'CODE128',
    'EAN13': 'EAN13',
    'CODE39': 'CODE39',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'QR': 'QR',
    'CODE128': 'CODE128',
    'EAN13': 'EAN13',
    'CODE39': 'CODE39',
  };

  @override
  final Iterable<Type> types = const <Type>[MemberCardFormat];
  @override
  final String wireName = 'MemberCardFormat';

  @override
  Object serialize(Serializers serializers, MemberCardFormat object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  MemberCardFormat deserialize(Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      MemberCardFormat.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
