// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'onboarding_recurring_item.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$OnboardingRecurringItem extends OnboardingRecurringItem {
  @override
  final String name;
  @override
  final String accountRef;
  @override
  final String envelopeRef;
  @override
  final int amountMinor;
  @override
  final int dueDay;

  factory _$OnboardingRecurringItem(
          [void Function(OnboardingRecurringItemBuilder)? updates]) =>
      (OnboardingRecurringItemBuilder()..update(updates))._build();

  _$OnboardingRecurringItem._(
      {required this.name,
      required this.accountRef,
      required this.envelopeRef,
      required this.amountMinor,
      required this.dueDay})
      : super._();
  @override
  OnboardingRecurringItem rebuild(
          void Function(OnboardingRecurringItemBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  OnboardingRecurringItemBuilder toBuilder() =>
      OnboardingRecurringItemBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is OnboardingRecurringItem &&
        name == other.name &&
        accountRef == other.accountRef &&
        envelopeRef == other.envelopeRef &&
        amountMinor == other.amountMinor &&
        dueDay == other.dueDay;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, name.hashCode);
    _$hash = $jc(_$hash, accountRef.hashCode);
    _$hash = $jc(_$hash, envelopeRef.hashCode);
    _$hash = $jc(_$hash, amountMinor.hashCode);
    _$hash = $jc(_$hash, dueDay.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'OnboardingRecurringItem')
          ..add('name', name)
          ..add('accountRef', accountRef)
          ..add('envelopeRef', envelopeRef)
          ..add('amountMinor', amountMinor)
          ..add('dueDay', dueDay))
        .toString();
  }
}

class OnboardingRecurringItemBuilder
    implements
        Builder<OnboardingRecurringItem, OnboardingRecurringItemBuilder> {
  _$OnboardingRecurringItem? _$v;

  String? _name;
  String? get name => _$this._name;
  set name(String? name) => _$this._name = name;

  String? _accountRef;
  String? get accountRef => _$this._accountRef;
  set accountRef(String? accountRef) => _$this._accountRef = accountRef;

  String? _envelopeRef;
  String? get envelopeRef => _$this._envelopeRef;
  set envelopeRef(String? envelopeRef) => _$this._envelopeRef = envelopeRef;

  int? _amountMinor;
  int? get amountMinor => _$this._amountMinor;
  set amountMinor(int? amountMinor) => _$this._amountMinor = amountMinor;

  int? _dueDay;
  int? get dueDay => _$this._dueDay;
  set dueDay(int? dueDay) => _$this._dueDay = dueDay;

  OnboardingRecurringItemBuilder() {
    OnboardingRecurringItem._defaults(this);
  }

  OnboardingRecurringItemBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _name = $v.name;
      _accountRef = $v.accountRef;
      _envelopeRef = $v.envelopeRef;
      _amountMinor = $v.amountMinor;
      _dueDay = $v.dueDay;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(OnboardingRecurringItem other) {
    _$v = other as _$OnboardingRecurringItem;
  }

  @override
  void update(void Function(OnboardingRecurringItemBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  OnboardingRecurringItem build() => _build();

  _$OnboardingRecurringItem _build() {
    final _$result = _$v ??
        _$OnboardingRecurringItem._(
          name: BuiltValueNullFieldError.checkNotNull(
              name, r'OnboardingRecurringItem', 'name'),
          accountRef: BuiltValueNullFieldError.checkNotNull(
              accountRef, r'OnboardingRecurringItem', 'accountRef'),
          envelopeRef: BuiltValueNullFieldError.checkNotNull(
              envelopeRef, r'OnboardingRecurringItem', 'envelopeRef'),
          amountMinor: BuiltValueNullFieldError.checkNotNull(
              amountMinor, r'OnboardingRecurringItem', 'amountMinor'),
          dueDay: BuiltValueNullFieldError.checkNotNull(
              dueDay, r'OnboardingRecurringItem', 'dueDay'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
