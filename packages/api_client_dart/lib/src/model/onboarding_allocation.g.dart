// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'onboarding_allocation.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$OnboardingAllocation extends OnboardingAllocation {
  @override
  final String accountRef;
  @override
  final String envelopeRef;
  @override
  final int amountMinor;

  factory _$OnboardingAllocation(
          [void Function(OnboardingAllocationBuilder)? updates]) =>
      (OnboardingAllocationBuilder()..update(updates))._build();

  _$OnboardingAllocation._(
      {required this.accountRef,
      required this.envelopeRef,
      required this.amountMinor})
      : super._();
  @override
  OnboardingAllocation rebuild(
          void Function(OnboardingAllocationBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  OnboardingAllocationBuilder toBuilder() =>
      OnboardingAllocationBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is OnboardingAllocation &&
        accountRef == other.accountRef &&
        envelopeRef == other.envelopeRef &&
        amountMinor == other.amountMinor;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, accountRef.hashCode);
    _$hash = $jc(_$hash, envelopeRef.hashCode);
    _$hash = $jc(_$hash, amountMinor.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'OnboardingAllocation')
          ..add('accountRef', accountRef)
          ..add('envelopeRef', envelopeRef)
          ..add('amountMinor', amountMinor))
        .toString();
  }
}

class OnboardingAllocationBuilder
    implements Builder<OnboardingAllocation, OnboardingAllocationBuilder> {
  _$OnboardingAllocation? _$v;

  String? _accountRef;
  String? get accountRef => _$this._accountRef;
  set accountRef(String? accountRef) => _$this._accountRef = accountRef;

  String? _envelopeRef;
  String? get envelopeRef => _$this._envelopeRef;
  set envelopeRef(String? envelopeRef) => _$this._envelopeRef = envelopeRef;

  int? _amountMinor;
  int? get amountMinor => _$this._amountMinor;
  set amountMinor(int? amountMinor) => _$this._amountMinor = amountMinor;

  OnboardingAllocationBuilder() {
    OnboardingAllocation._defaults(this);
  }

  OnboardingAllocationBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _accountRef = $v.accountRef;
      _envelopeRef = $v.envelopeRef;
      _amountMinor = $v.amountMinor;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(OnboardingAllocation other) {
    _$v = other as _$OnboardingAllocation;
  }

  @override
  void update(void Function(OnboardingAllocationBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  OnboardingAllocation build() => _build();

  _$OnboardingAllocation _build() {
    final _$result = _$v ??
        _$OnboardingAllocation._(
          accountRef: BuiltValueNullFieldError.checkNotNull(
              accountRef, r'OnboardingAllocation', 'accountRef'),
          envelopeRef: BuiltValueNullFieldError.checkNotNull(
              envelopeRef, r'OnboardingAllocation', 'envelopeRef'),
          amountMinor: BuiltValueNullFieldError.checkNotNull(
              amountMinor, r'OnboardingAllocation', 'amountMinor'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
