// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'onboarding_ref.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$OnboardingRef extends OnboardingRef {
  @override
  final String clientRef;
  @override
  final String id;

  factory _$OnboardingRef([void Function(OnboardingRefBuilder)? updates]) =>
      (OnboardingRefBuilder()..update(updates))._build();

  _$OnboardingRef._({required this.clientRef, required this.id}) : super._();
  @override
  OnboardingRef rebuild(void Function(OnboardingRefBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  OnboardingRefBuilder toBuilder() => OnboardingRefBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is OnboardingRef &&
        clientRef == other.clientRef &&
        id == other.id;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, clientRef.hashCode);
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'OnboardingRef')
          ..add('clientRef', clientRef)
          ..add('id', id))
        .toString();
  }
}

class OnboardingRefBuilder
    implements Builder<OnboardingRef, OnboardingRefBuilder> {
  _$OnboardingRef? _$v;

  String? _clientRef;
  String? get clientRef => _$this._clientRef;
  set clientRef(String? clientRef) => _$this._clientRef = clientRef;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  OnboardingRefBuilder() {
    OnboardingRef._defaults(this);
  }

  OnboardingRefBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _clientRef = $v.clientRef;
      _id = $v.id;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(OnboardingRef other) {
    _$v = other as _$OnboardingRef;
  }

  @override
  void update(void Function(OnboardingRefBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  OnboardingRef build() => _build();

  _$OnboardingRef _build() {
    final _$result = _$v ??
        _$OnboardingRef._(
          clientRef: BuiltValueNullFieldError.checkNotNull(
              clientRef, r'OnboardingRef', 'clientRef'),
          id: BuiltValueNullFieldError.checkNotNull(id, r'OnboardingRef', 'id'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
