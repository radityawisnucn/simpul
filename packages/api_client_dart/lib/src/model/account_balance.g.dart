// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'account_balance.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$AccountBalance extends AccountBalance {
  @override
  final String id;
  @override
  final int balanceMinor;

  factory _$AccountBalance([void Function(AccountBalanceBuilder)? updates]) =>
      (AccountBalanceBuilder()..update(updates))._build();

  _$AccountBalance._({required this.id, required this.balanceMinor})
      : super._();
  @override
  AccountBalance rebuild(void Function(AccountBalanceBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  AccountBalanceBuilder toBuilder() => AccountBalanceBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is AccountBalance &&
        id == other.id &&
        balanceMinor == other.balanceMinor;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, balanceMinor.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'AccountBalance')
          ..add('id', id)
          ..add('balanceMinor', balanceMinor))
        .toString();
  }
}

class AccountBalanceBuilder
    implements Builder<AccountBalance, AccountBalanceBuilder> {
  _$AccountBalance? _$v;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  int? _balanceMinor;
  int? get balanceMinor => _$this._balanceMinor;
  set balanceMinor(int? balanceMinor) => _$this._balanceMinor = balanceMinor;

  AccountBalanceBuilder() {
    AccountBalance._defaults(this);
  }

  AccountBalanceBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _id = $v.id;
      _balanceMinor = $v.balanceMinor;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(AccountBalance other) {
    _$v = other as _$AccountBalance;
  }

  @override
  void update(void Function(AccountBalanceBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  AccountBalance build() => _build();

  _$AccountBalance _build() {
    final _$result = _$v ??
        _$AccountBalance._(
          id: BuiltValueNullFieldError.checkNotNull(
              id, r'AccountBalance', 'id'),
          balanceMinor: BuiltValueNullFieldError.checkNotNull(
              balanceMinor, r'AccountBalance', 'balanceMinor'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
