// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'onboarding_complete.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$OnboardingComplete extends OnboardingComplete {
  @override
  final OnboardingProfile profile;
  @override
  final BuiltList<OnboardingAccount> accounts;
  @override
  final BuiltList<OnboardingEnvelope> envelopes;
  @override
  final BuiltList<OnboardingAllocation> allocations;
  @override
  final BuiltList<JsonObject>? assets;
  @override
  final BuiltList<OnboardingRecurringItem>? recurringItems;

  factory _$OnboardingComplete(
          [void Function(OnboardingCompleteBuilder)? updates]) =>
      (OnboardingCompleteBuilder()..update(updates))._build();

  _$OnboardingComplete._(
      {required this.profile,
      required this.accounts,
      required this.envelopes,
      required this.allocations,
      this.assets,
      this.recurringItems})
      : super._();
  @override
  OnboardingComplete rebuild(
          void Function(OnboardingCompleteBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  OnboardingCompleteBuilder toBuilder() =>
      OnboardingCompleteBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is OnboardingComplete &&
        profile == other.profile &&
        accounts == other.accounts &&
        envelopes == other.envelopes &&
        allocations == other.allocations &&
        assets == other.assets &&
        recurringItems == other.recurringItems;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, profile.hashCode);
    _$hash = $jc(_$hash, accounts.hashCode);
    _$hash = $jc(_$hash, envelopes.hashCode);
    _$hash = $jc(_$hash, allocations.hashCode);
    _$hash = $jc(_$hash, assets.hashCode);
    _$hash = $jc(_$hash, recurringItems.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'OnboardingComplete')
          ..add('profile', profile)
          ..add('accounts', accounts)
          ..add('envelopes', envelopes)
          ..add('allocations', allocations)
          ..add('assets', assets)
          ..add('recurringItems', recurringItems))
        .toString();
  }
}

class OnboardingCompleteBuilder
    implements Builder<OnboardingComplete, OnboardingCompleteBuilder> {
  _$OnboardingComplete? _$v;

  OnboardingProfileBuilder? _profile;
  OnboardingProfileBuilder get profile =>
      _$this._profile ??= OnboardingProfileBuilder();
  set profile(OnboardingProfileBuilder? profile) => _$this._profile = profile;

  ListBuilder<OnboardingAccount>? _accounts;
  ListBuilder<OnboardingAccount> get accounts =>
      _$this._accounts ??= ListBuilder<OnboardingAccount>();
  set accounts(ListBuilder<OnboardingAccount>? accounts) =>
      _$this._accounts = accounts;

  ListBuilder<OnboardingEnvelope>? _envelopes;
  ListBuilder<OnboardingEnvelope> get envelopes =>
      _$this._envelopes ??= ListBuilder<OnboardingEnvelope>();
  set envelopes(ListBuilder<OnboardingEnvelope>? envelopes) =>
      _$this._envelopes = envelopes;

  ListBuilder<OnboardingAllocation>? _allocations;
  ListBuilder<OnboardingAllocation> get allocations =>
      _$this._allocations ??= ListBuilder<OnboardingAllocation>();
  set allocations(ListBuilder<OnboardingAllocation>? allocations) =>
      _$this._allocations = allocations;

  ListBuilder<JsonObject>? _assets;
  ListBuilder<JsonObject> get assets =>
      _$this._assets ??= ListBuilder<JsonObject>();
  set assets(ListBuilder<JsonObject>? assets) => _$this._assets = assets;

  ListBuilder<OnboardingRecurringItem>? _recurringItems;
  ListBuilder<OnboardingRecurringItem> get recurringItems =>
      _$this._recurringItems ??= ListBuilder<OnboardingRecurringItem>();
  set recurringItems(ListBuilder<OnboardingRecurringItem>? recurringItems) =>
      _$this._recurringItems = recurringItems;

  OnboardingCompleteBuilder() {
    OnboardingComplete._defaults(this);
  }

  OnboardingCompleteBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _profile = $v.profile.toBuilder();
      _accounts = $v.accounts.toBuilder();
      _envelopes = $v.envelopes.toBuilder();
      _allocations = $v.allocations.toBuilder();
      _assets = $v.assets?.toBuilder();
      _recurringItems = $v.recurringItems?.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(OnboardingComplete other) {
    _$v = other as _$OnboardingComplete;
  }

  @override
  void update(void Function(OnboardingCompleteBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  OnboardingComplete build() => _build();

  _$OnboardingComplete _build() {
    _$OnboardingComplete _$result;
    try {
      _$result = _$v ??
          _$OnboardingComplete._(
            profile: profile.build(),
            accounts: accounts.build(),
            envelopes: envelopes.build(),
            allocations: allocations.build(),
            assets: _assets?.build(),
            recurringItems: _recurringItems?.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'profile';
        profile.build();
        _$failedField = 'accounts';
        accounts.build();
        _$failedField = 'envelopes';
        envelopes.build();
        _$failedField = 'allocations';
        allocations.build();
        _$failedField = 'assets';
        _assets?.build();
        _$failedField = 'recurringItems';
        _recurringItems?.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'OnboardingComplete', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
