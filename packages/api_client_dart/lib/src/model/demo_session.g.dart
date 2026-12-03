// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'demo_session.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$DemoSession extends DemoSession {
  @override
  final Me user;

  factory _$DemoSession([void Function(DemoSessionBuilder)? updates]) =>
      (DemoSessionBuilder()..update(updates))._build();

  _$DemoSession._({required this.user}) : super._();
  @override
  DemoSession rebuild(void Function(DemoSessionBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  DemoSessionBuilder toBuilder() => DemoSessionBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is DemoSession && user == other.user;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, user.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'DemoSession')..add('user', user))
        .toString();
  }
}

class DemoSessionBuilder implements Builder<DemoSession, DemoSessionBuilder> {
  _$DemoSession? _$v;

  MeBuilder? _user;
  MeBuilder get user => _$this._user ??= MeBuilder();
  set user(MeBuilder? user) => _$this._user = user;

  DemoSessionBuilder() {
    DemoSession._defaults(this);
  }

  DemoSessionBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _user = $v.user.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(DemoSession other) {
    _$v = other as _$DemoSession;
  }

  @override
  void update(void Function(DemoSessionBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  DemoSession build() => _build();

  _$DemoSession _build() {
    _$DemoSession _$result;
    try {
      _$result = _$v ??
          _$DemoSession._(
            user: user.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'user';
        user.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'DemoSession', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
