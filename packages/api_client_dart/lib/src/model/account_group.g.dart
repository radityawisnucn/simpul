// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'account_group.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$AccountGroup extends AccountGroup {
  @override
  final String? institutionCode;
  @override
  final String institutionName;
  @override
  final BuiltList<Account> accounts;
  @override
  final BuiltList<Money> subtotals;

  factory _$AccountGroup([void Function(AccountGroupBuilder)? updates]) =>
      (AccountGroupBuilder()..update(updates))._build();

  _$AccountGroup._(
      {this.institutionCode,
      required this.institutionName,
      required this.accounts,
      required this.subtotals})
      : super._();
  @override
  AccountGroup rebuild(void Function(AccountGroupBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  AccountGroupBuilder toBuilder() => AccountGroupBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is AccountGroup &&
        institutionCode == other.institutionCode &&
        institutionName == other.institutionName &&
        accounts == other.accounts &&
        subtotals == other.subtotals;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, institutionCode.hashCode);
    _$hash = $jc(_$hash, institutionName.hashCode);
    _$hash = $jc(_$hash, accounts.hashCode);
    _$hash = $jc(_$hash, subtotals.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'AccountGroup')
          ..add('institutionCode', institutionCode)
          ..add('institutionName', institutionName)
          ..add('accounts', accounts)
          ..add('subtotals', subtotals))
        .toString();
  }
}

class AccountGroupBuilder
    implements Builder<AccountGroup, AccountGroupBuilder> {
  _$AccountGroup? _$v;

  String? _institutionCode;
  String? get institutionCode => _$this._institutionCode;
  set institutionCode(String? institutionCode) =>
      _$this._institutionCode = institutionCode;

  String? _institutionName;
  String? get institutionName => _$this._institutionName;
  set institutionName(String? institutionName) =>
      _$this._institutionName = institutionName;

  ListBuilder<Account>? _accounts;
  ListBuilder<Account> get accounts =>
      _$this._accounts ??= ListBuilder<Account>();
  set accounts(ListBuilder<Account>? accounts) => _$this._accounts = accounts;

  ListBuilder<Money>? _subtotals;
  ListBuilder<Money> get subtotals =>
      _$this._subtotals ??= ListBuilder<Money>();
  set subtotals(ListBuilder<Money>? subtotals) => _$this._subtotals = subtotals;

  AccountGroupBuilder() {
    AccountGroup._defaults(this);
  }

  AccountGroupBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _institutionCode = $v.institutionCode;
      _institutionName = $v.institutionName;
      _accounts = $v.accounts.toBuilder();
      _subtotals = $v.subtotals.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(AccountGroup other) {
    _$v = other as _$AccountGroup;
  }

  @override
  void update(void Function(AccountGroupBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  AccountGroup build() => _build();

  _$AccountGroup _build() {
    _$AccountGroup _$result;
    try {
      _$result = _$v ??
          _$AccountGroup._(
            institutionCode: institutionCode,
            institutionName: BuiltValueNullFieldError.checkNotNull(
                institutionName, r'AccountGroup', 'institutionName'),
            accounts: accounts.build(),
            subtotals: subtotals.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'accounts';
        accounts.build();
        _$failedField = 'subtotals';
        subtotals.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'AccountGroup', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
