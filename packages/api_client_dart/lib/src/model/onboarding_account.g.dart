// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'onboarding_account.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$OnboardingAccount extends OnboardingAccount {
  @override
  final String clientRef;
  @override
  final String? parentRef;
  @override
  final AccountType? type;
  @override
  final String? institutionCode;
  @override
  final String? institutionName;
  @override
  final String name;
  @override
  final String? cardDesign;
  @override
  final Currency? currency;
  @override
  final bool? isBudgeted;
  @override
  final int? openingBalanceMinor;

  factory _$OnboardingAccount(
          [void Function(OnboardingAccountBuilder)? updates]) =>
      (OnboardingAccountBuilder()..update(updates))._build();

  _$OnboardingAccount._(
      {required this.clientRef,
      this.parentRef,
      this.type,
      this.institutionCode,
      this.institutionName,
      required this.name,
      this.cardDesign,
      this.currency,
      this.isBudgeted,
      this.openingBalanceMinor})
      : super._();
  @override
  OnboardingAccount rebuild(void Function(OnboardingAccountBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  OnboardingAccountBuilder toBuilder() =>
      OnboardingAccountBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is OnboardingAccount &&
        clientRef == other.clientRef &&
        parentRef == other.parentRef &&
        type == other.type &&
        institutionCode == other.institutionCode &&
        institutionName == other.institutionName &&
        name == other.name &&
        cardDesign == other.cardDesign &&
        currency == other.currency &&
        isBudgeted == other.isBudgeted &&
        openingBalanceMinor == other.openingBalanceMinor;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, clientRef.hashCode);
    _$hash = $jc(_$hash, parentRef.hashCode);
    _$hash = $jc(_$hash, type.hashCode);
    _$hash = $jc(_$hash, institutionCode.hashCode);
    _$hash = $jc(_$hash, institutionName.hashCode);
    _$hash = $jc(_$hash, name.hashCode);
    _$hash = $jc(_$hash, cardDesign.hashCode);
    _$hash = $jc(_$hash, currency.hashCode);
    _$hash = $jc(_$hash, isBudgeted.hashCode);
    _$hash = $jc(_$hash, openingBalanceMinor.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'OnboardingAccount')
          ..add('clientRef', clientRef)
          ..add('parentRef', parentRef)
          ..add('type', type)
          ..add('institutionCode', institutionCode)
          ..add('institutionName', institutionName)
          ..add('name', name)
          ..add('cardDesign', cardDesign)
          ..add('currency', currency)
          ..add('isBudgeted', isBudgeted)
          ..add('openingBalanceMinor', openingBalanceMinor))
        .toString();
  }
}

class OnboardingAccountBuilder
    implements Builder<OnboardingAccount, OnboardingAccountBuilder> {
  _$OnboardingAccount? _$v;

  String? _clientRef;
  String? get clientRef => _$this._clientRef;
  set clientRef(String? clientRef) => _$this._clientRef = clientRef;

  String? _parentRef;
  String? get parentRef => _$this._parentRef;
  set parentRef(String? parentRef) => _$this._parentRef = parentRef;

  AccountType? _type;
  AccountType? get type => _$this._type;
  set type(AccountType? type) => _$this._type = type;

  String? _institutionCode;
  String? get institutionCode => _$this._institutionCode;
  set institutionCode(String? institutionCode) =>
      _$this._institutionCode = institutionCode;

  String? _institutionName;
  String? get institutionName => _$this._institutionName;
  set institutionName(String? institutionName) =>
      _$this._institutionName = institutionName;

  String? _name;
  String? get name => _$this._name;
  set name(String? name) => _$this._name = name;

  String? _cardDesign;
  String? get cardDesign => _$this._cardDesign;
  set cardDesign(String? cardDesign) => _$this._cardDesign = cardDesign;

  Currency? _currency;
  Currency? get currency => _$this._currency;
  set currency(Currency? currency) => _$this._currency = currency;

  bool? _isBudgeted;
  bool? get isBudgeted => _$this._isBudgeted;
  set isBudgeted(bool? isBudgeted) => _$this._isBudgeted = isBudgeted;

  int? _openingBalanceMinor;
  int? get openingBalanceMinor => _$this._openingBalanceMinor;
  set openingBalanceMinor(int? openingBalanceMinor) =>
      _$this._openingBalanceMinor = openingBalanceMinor;

  OnboardingAccountBuilder() {
    OnboardingAccount._defaults(this);
  }

  OnboardingAccountBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _clientRef = $v.clientRef;
      _parentRef = $v.parentRef;
      _type = $v.type;
      _institutionCode = $v.institutionCode;
      _institutionName = $v.institutionName;
      _name = $v.name;
      _cardDesign = $v.cardDesign;
      _currency = $v.currency;
      _isBudgeted = $v.isBudgeted;
      _openingBalanceMinor = $v.openingBalanceMinor;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(OnboardingAccount other) {
    _$v = other as _$OnboardingAccount;
  }

  @override
  void update(void Function(OnboardingAccountBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  OnboardingAccount build() => _build();

  _$OnboardingAccount _build() {
    final _$result = _$v ??
        _$OnboardingAccount._(
          clientRef: BuiltValueNullFieldError.checkNotNull(
              clientRef, r'OnboardingAccount', 'clientRef'),
          parentRef: parentRef,
          type: type,
          institutionCode: institutionCode,
          institutionName: institutionName,
          name: BuiltValueNullFieldError.checkNotNull(
              name, r'OnboardingAccount', 'name'),
          cardDesign: cardDesign,
          currency: currency,
          isBudgeted: isBudgeted,
          openingBalanceMinor: openingBalanceMinor,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
