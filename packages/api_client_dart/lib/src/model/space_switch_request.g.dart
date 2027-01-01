// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'space_switch_request.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$SpaceSwitchRequest extends SpaceSwitchRequest {
  @override
  final String spaceId;
  @override
  final String? refreshToken;

  factory _$SpaceSwitchRequest(
          [void Function(SpaceSwitchRequestBuilder)? updates]) =>
      (SpaceSwitchRequestBuilder()..update(updates))._build();

  _$SpaceSwitchRequest._({required this.spaceId, this.refreshToken})
      : super._();
  @override
  SpaceSwitchRequest rebuild(
          void Function(SpaceSwitchRequestBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  SpaceSwitchRequestBuilder toBuilder() =>
      SpaceSwitchRequestBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is SpaceSwitchRequest &&
        spaceId == other.spaceId &&
        refreshToken == other.refreshToken;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, spaceId.hashCode);
    _$hash = $jc(_$hash, refreshToken.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'SpaceSwitchRequest')
          ..add('spaceId', spaceId)
          ..add('refreshToken', refreshToken))
        .toString();
  }
}

class SpaceSwitchRequestBuilder
    implements Builder<SpaceSwitchRequest, SpaceSwitchRequestBuilder> {
  _$SpaceSwitchRequest? _$v;

  String? _spaceId;
  String? get spaceId => _$this._spaceId;
  set spaceId(String? spaceId) => _$this._spaceId = spaceId;

  String? _refreshToken;
  String? get refreshToken => _$this._refreshToken;
  set refreshToken(String? refreshToken) => _$this._refreshToken = refreshToken;

  SpaceSwitchRequestBuilder() {
    SpaceSwitchRequest._defaults(this);
  }

  SpaceSwitchRequestBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _spaceId = $v.spaceId;
      _refreshToken = $v.refreshToken;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(SpaceSwitchRequest other) {
    _$v = other as _$SpaceSwitchRequest;
  }

  @override
  void update(void Function(SpaceSwitchRequestBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  SpaceSwitchRequest build() => _build();

  _$SpaceSwitchRequest _build() {
    final _$result = _$v ??
        _$SpaceSwitchRequest._(
          spaceId: BuiltValueNullFieldError.checkNotNull(
              spaceId, r'SpaceSwitchRequest', 'spaceId'),
          refreshToken: refreshToken,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
