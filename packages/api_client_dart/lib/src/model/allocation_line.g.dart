// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'allocation_line.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$AllocationLine extends AllocationLine {
  @override
  final String envelopeId;
  @override
  final int amountMinor;

  factory _$AllocationLine([void Function(AllocationLineBuilder)? updates]) =>
      (AllocationLineBuilder()..update(updates))._build();

  _$AllocationLine._({required this.envelopeId, required this.amountMinor})
      : super._();
  @override
  AllocationLine rebuild(void Function(AllocationLineBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  AllocationLineBuilder toBuilder() => AllocationLineBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is AllocationLine &&
        envelopeId == other.envelopeId &&
        amountMinor == other.amountMinor;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, envelopeId.hashCode);
    _$hash = $jc(_$hash, amountMinor.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'AllocationLine')
          ..add('envelopeId', envelopeId)
          ..add('amountMinor', amountMinor))
        .toString();
  }
}

class AllocationLineBuilder
    implements Builder<AllocationLine, AllocationLineBuilder> {
  _$AllocationLine? _$v;

  String? _envelopeId;
  String? get envelopeId => _$this._envelopeId;
  set envelopeId(String? envelopeId) => _$this._envelopeId = envelopeId;

  int? _amountMinor;
  int? get amountMinor => _$this._amountMinor;
  set amountMinor(int? amountMinor) => _$this._amountMinor = amountMinor;

  AllocationLineBuilder() {
    AllocationLine._defaults(this);
  }

  AllocationLineBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _envelopeId = $v.envelopeId;
      _amountMinor = $v.amountMinor;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(AllocationLine other) {
    _$v = other as _$AllocationLine;
  }

  @override
  void update(void Function(AllocationLineBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  AllocationLine build() => _build();

  _$AllocationLine _build() {
    final _$result = _$v ??
        _$AllocationLine._(
          envelopeId: BuiltValueNullFieldError.checkNotNull(
              envelopeId, r'AllocationLine', 'envelopeId'),
          amountMinor: BuiltValueNullFieldError.checkNotNull(
              amountMinor, r'AllocationLine', 'amountMinor'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
