// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'onboarding_result.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$OnboardingResult extends OnboardingResult {
  @override
  final bool isOnboarded;
  @override
  final BuiltList<OnboardingRef> accounts;
  @override
  final BuiltList<OnboardingRef> envelopes;

  factory _$OnboardingResult(
          [void Function(OnboardingResultBuilder)? updates]) =>
      (OnboardingResultBuilder()..update(updates))._build();

  _$OnboardingResult._(
      {required this.isOnboarded,
      required this.accounts,
      required this.envelopes})
      : super._();
  @override
  OnboardingResult rebuild(void Function(OnboardingResultBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  OnboardingResultBuilder toBuilder() =>
      OnboardingResultBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is OnboardingResult &&
        isOnboarded == other.isOnboarded &&
        accounts == other.accounts &&
        envelopes == other.envelopes;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, isOnboarded.hashCode);
    _$hash = $jc(_$hash, accounts.hashCode);
    _$hash = $jc(_$hash, envelopes.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'OnboardingResult')
          ..add('isOnboarded', isOnboarded)
          ..add('accounts', accounts)
          ..add('envelopes', envelopes))
        .toString();
  }
}

class OnboardingResultBuilder
    implements Builder<OnboardingResult, OnboardingResultBuilder> {
  _$OnboardingResult? _$v;

  bool? _isOnboarded;
  bool? get isOnboarded => _$this._isOnboarded;
  set isOnboarded(bool? isOnboarded) => _$this._isOnboarded = isOnboarded;

  ListBuilder<OnboardingRef>? _accounts;
  ListBuilder<OnboardingRef> get accounts =>
      _$this._accounts ??= ListBuilder<OnboardingRef>();
  set accounts(ListBuilder<OnboardingRef>? accounts) =>
      _$this._accounts = accounts;

  ListBuilder<OnboardingRef>? _envelopes;
  ListBuilder<OnboardingRef> get envelopes =>
      _$this._envelopes ??= ListBuilder<OnboardingRef>();
  set envelopes(ListBuilder<OnboardingRef>? envelopes) =>
      _$this._envelopes = envelopes;

  OnboardingResultBuilder() {
    OnboardingResult._defaults(this);
  }

  OnboardingResultBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _isOnboarded = $v.isOnboarded;
      _accounts = $v.accounts.toBuilder();
      _envelopes = $v.envelopes.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(OnboardingResult other) {
    _$v = other as _$OnboardingResult;
  }

  @override
  void update(void Function(OnboardingResultBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  OnboardingResult build() => _build();

  _$OnboardingResult _build() {
    _$OnboardingResult _$result;
    try {
      _$result = _$v ??
          _$OnboardingResult._(
            isOnboarded: BuiltValueNullFieldError.checkNotNull(
                isOnboarded, r'OnboardingResult', 'isOnboarded'),
            accounts: accounts.build(),
            envelopes: envelopes.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'accounts';
        accounts.build();
        _$failedField = 'envelopes';
        envelopes.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'OnboardingResult', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
