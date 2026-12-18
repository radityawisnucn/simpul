// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'allocation_shortfall.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const AllocationShortfallBasisEnum _$allocationShortfallBasisEnum_LIMIT =
    const AllocationShortfallBasisEnum._('LIMIT');
const AllocationShortfallBasisEnum _$allocationShortfallBasisEnum_TARGET =
    const AllocationShortfallBasisEnum._('TARGET');

AllocationShortfallBasisEnum _$allocationShortfallBasisEnumValueOf(
    String name) {
  switch (name) {
    case 'LIMIT':
      return _$allocationShortfallBasisEnum_LIMIT;
    case 'TARGET':
      return _$allocationShortfallBasisEnum_TARGET;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<AllocationShortfallBasisEnum>
    _$allocationShortfallBasisEnumValues =
    BuiltSet<AllocationShortfallBasisEnum>(const <AllocationShortfallBasisEnum>[
  _$allocationShortfallBasisEnum_LIMIT,
  _$allocationShortfallBasisEnum_TARGET,
]);

Serializer<AllocationShortfallBasisEnum>
    _$allocationShortfallBasisEnumSerializer =
    _$AllocationShortfallBasisEnumSerializer();

class _$AllocationShortfallBasisEnumSerializer
    implements PrimitiveSerializer<AllocationShortfallBasisEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'LIMIT': 'LIMIT',
    'TARGET': 'TARGET',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'LIMIT': 'LIMIT',
    'TARGET': 'TARGET',
  };

  @override
  final Iterable<Type> types = const <Type>[AllocationShortfallBasisEnum];
  @override
  final String wireName = 'AllocationShortfallBasisEnum';

  @override
  Object serialize(Serializers serializers, AllocationShortfallBasisEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  AllocationShortfallBasisEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      AllocationShortfallBasisEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$AllocationShortfall extends AllocationShortfall {
  @override
  final String envelopeId;
  @override
  final int suggestedMinor;
  @override
  final AllocationShortfallBasisEnum basis;

  factory _$AllocationShortfall(
          [void Function(AllocationShortfallBuilder)? updates]) =>
      (AllocationShortfallBuilder()..update(updates))._build();

  _$AllocationShortfall._(
      {required this.envelopeId,
      required this.suggestedMinor,
      required this.basis})
      : super._();
  @override
  AllocationShortfall rebuild(
          void Function(AllocationShortfallBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  AllocationShortfallBuilder toBuilder() =>
      AllocationShortfallBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is AllocationShortfall &&
        envelopeId == other.envelopeId &&
        suggestedMinor == other.suggestedMinor &&
        basis == other.basis;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, envelopeId.hashCode);
    _$hash = $jc(_$hash, suggestedMinor.hashCode);
    _$hash = $jc(_$hash, basis.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'AllocationShortfall')
          ..add('envelopeId', envelopeId)
          ..add('suggestedMinor', suggestedMinor)
          ..add('basis', basis))
        .toString();
  }
}

class AllocationShortfallBuilder
    implements Builder<AllocationShortfall, AllocationShortfallBuilder> {
  _$AllocationShortfall? _$v;

  String? _envelopeId;
  String? get envelopeId => _$this._envelopeId;
  set envelopeId(String? envelopeId) => _$this._envelopeId = envelopeId;

  int? _suggestedMinor;
  int? get suggestedMinor => _$this._suggestedMinor;
  set suggestedMinor(int? suggestedMinor) =>
      _$this._suggestedMinor = suggestedMinor;

  AllocationShortfallBasisEnum? _basis;
  AllocationShortfallBasisEnum? get basis => _$this._basis;
  set basis(AllocationShortfallBasisEnum? basis) => _$this._basis = basis;

  AllocationShortfallBuilder() {
    AllocationShortfall._defaults(this);
  }

  AllocationShortfallBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _envelopeId = $v.envelopeId;
      _suggestedMinor = $v.suggestedMinor;
      _basis = $v.basis;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(AllocationShortfall other) {
    _$v = other as _$AllocationShortfall;
  }

  @override
  void update(void Function(AllocationShortfallBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  AllocationShortfall build() => _build();

  _$AllocationShortfall _build() {
    final _$result = _$v ??
        _$AllocationShortfall._(
          envelopeId: BuiltValueNullFieldError.checkNotNull(
              envelopeId, r'AllocationShortfall', 'envelopeId'),
          suggestedMinor: BuiltValueNullFieldError.checkNotNull(
              suggestedMinor, r'AllocationShortfall', 'suggestedMinor'),
          basis: BuiltValueNullFieldError.checkNotNull(
              basis, r'AllocationShortfall', 'basis'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
