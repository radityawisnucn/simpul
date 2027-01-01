// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'google_request.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$GoogleRequest extends GoogleRequest {
  @override
  final String idToken;
  @override
  final String? demoToken;

  factory _$GoogleRequest([void Function(GoogleRequestBuilder)? updates]) =>
      (GoogleRequestBuilder()..update(updates))._build();

  _$GoogleRequest._({required this.idToken, this.demoToken}) : super._();
  @override
  GoogleRequest rebuild(void Function(GoogleRequestBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  GoogleRequestBuilder toBuilder() => GoogleRequestBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is GoogleRequest &&
        idToken == other.idToken &&
        demoToken == other.demoToken;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, idToken.hashCode);
    _$hash = $jc(_$hash, demoToken.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'GoogleRequest')
          ..add('idToken', idToken)
          ..add('demoToken', demoToken))
        .toString();
  }
}

class GoogleRequestBuilder
    implements Builder<GoogleRequest, GoogleRequestBuilder> {
  _$GoogleRequest? _$v;

  String? _idToken;
  String? get idToken => _$this._idToken;
  set idToken(String? idToken) => _$this._idToken = idToken;

  String? _demoToken;
  String? get demoToken => _$this._demoToken;
  set demoToken(String? demoToken) => _$this._demoToken = demoToken;

  GoogleRequestBuilder() {
    GoogleRequest._defaults(this);
  }

  GoogleRequestBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _idToken = $v.idToken;
      _demoToken = $v.demoToken;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(GoogleRequest other) {
    _$v = other as _$GoogleRequest;
  }

  @override
  void update(void Function(GoogleRequestBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  GoogleRequest build() => _build();

  _$GoogleRequest _build() {
    final _$result = _$v ??
        _$GoogleRequest._(
          idToken: BuiltValueNullFieldError.checkNotNull(
              idToken, r'GoogleRequest', 'idToken'),
          demoToken: demoToken,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
