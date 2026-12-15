// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'onboarding_envelope.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$OnboardingEnvelope extends OnboardingEnvelope {
  @override
  final String clientRef;
  @override
  final String name;
  @override
  final EnvelopeKind kind;
  @override
  final String? icon;
  @override
  final BudgetPeriod? budgetPeriod;
  @override
  final int? budgetLimitMinor;
  @override
  final int? targetMinor;
  @override
  final Date? targetDate;

  factory _$OnboardingEnvelope(
          [void Function(OnboardingEnvelopeBuilder)? updates]) =>
      (OnboardingEnvelopeBuilder()..update(updates))._build();

  _$OnboardingEnvelope._(
      {required this.clientRef,
      required this.name,
      required this.kind,
      this.icon,
      this.budgetPeriod,
      this.budgetLimitMinor,
      this.targetMinor,
      this.targetDate})
      : super._();
  @override
  OnboardingEnvelope rebuild(
          void Function(OnboardingEnvelopeBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  OnboardingEnvelopeBuilder toBuilder() =>
      OnboardingEnvelopeBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is OnboardingEnvelope &&
        clientRef == other.clientRef &&
        name == other.name &&
        kind == other.kind &&
        icon == other.icon &&
        budgetPeriod == other.budgetPeriod &&
        budgetLimitMinor == other.budgetLimitMinor &&
        targetMinor == other.targetMinor &&
        targetDate == other.targetDate;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, clientRef.hashCode);
    _$hash = $jc(_$hash, name.hashCode);
    _$hash = $jc(_$hash, kind.hashCode);
    _$hash = $jc(_$hash, icon.hashCode);
    _$hash = $jc(_$hash, budgetPeriod.hashCode);
    _$hash = $jc(_$hash, budgetLimitMinor.hashCode);
    _$hash = $jc(_$hash, targetMinor.hashCode);
    _$hash = $jc(_$hash, targetDate.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'OnboardingEnvelope')
          ..add('clientRef', clientRef)
          ..add('name', name)
          ..add('kind', kind)
          ..add('icon', icon)
          ..add('budgetPeriod', budgetPeriod)
          ..add('budgetLimitMinor', budgetLimitMinor)
          ..add('targetMinor', targetMinor)
          ..add('targetDate', targetDate))
        .toString();
  }
}

class OnboardingEnvelopeBuilder
    implements Builder<OnboardingEnvelope, OnboardingEnvelopeBuilder> {
  _$OnboardingEnvelope? _$v;

  String? _clientRef;
  String? get clientRef => _$this._clientRef;
  set clientRef(String? clientRef) => _$this._clientRef = clientRef;

  String? _name;
  String? get name => _$this._name;
  set name(String? name) => _$this._name = name;

  EnvelopeKind? _kind;
  EnvelopeKind? get kind => _$this._kind;
  set kind(EnvelopeKind? kind) => _$this._kind = kind;

  String? _icon;
  String? get icon => _$this._icon;
  set icon(String? icon) => _$this._icon = icon;

  BudgetPeriod? _budgetPeriod;
  BudgetPeriod? get budgetPeriod => _$this._budgetPeriod;
  set budgetPeriod(BudgetPeriod? budgetPeriod) =>
      _$this._budgetPeriod = budgetPeriod;

  int? _budgetLimitMinor;
  int? get budgetLimitMinor => _$this._budgetLimitMinor;
  set budgetLimitMinor(int? budgetLimitMinor) =>
      _$this._budgetLimitMinor = budgetLimitMinor;

  int? _targetMinor;
  int? get targetMinor => _$this._targetMinor;
  set targetMinor(int? targetMinor) => _$this._targetMinor = targetMinor;

  Date? _targetDate;
  Date? get targetDate => _$this._targetDate;
  set targetDate(Date? targetDate) => _$this._targetDate = targetDate;

  OnboardingEnvelopeBuilder() {
    OnboardingEnvelope._defaults(this);
  }

  OnboardingEnvelopeBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _clientRef = $v.clientRef;
      _name = $v.name;
      _kind = $v.kind;
      _icon = $v.icon;
      _budgetPeriod = $v.budgetPeriod;
      _budgetLimitMinor = $v.budgetLimitMinor;
      _targetMinor = $v.targetMinor;
      _targetDate = $v.targetDate;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(OnboardingEnvelope other) {
    _$v = other as _$OnboardingEnvelope;
  }

  @override
  void update(void Function(OnboardingEnvelopeBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  OnboardingEnvelope build() => _build();

  _$OnboardingEnvelope _build() {
    final _$result = _$v ??
        _$OnboardingEnvelope._(
          clientRef: BuiltValueNullFieldError.checkNotNull(
              clientRef, r'OnboardingEnvelope', 'clientRef'),
          name: BuiltValueNullFieldError.checkNotNull(
              name, r'OnboardingEnvelope', 'name'),
          kind: BuiltValueNullFieldError.checkNotNull(
              kind, r'OnboardingEnvelope', 'kind'),
          icon: icon,
          budgetPeriod: budgetPeriod,
          budgetLimitMinor: budgetLimitMinor,
          targetMinor: targetMinor,
          targetDate: targetDate,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
