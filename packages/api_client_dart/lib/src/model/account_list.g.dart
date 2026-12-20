// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'account_list.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$AccountList extends AccountList {
  @override
  final BuiltList<AccountGroup> groups;
  @override
  final BuiltList<Money> totals;
  @override
  final Money? grandTotal;
  @override
  final FxRef? fx;

  factory _$AccountList([void Function(AccountListBuilder)? updates]) =>
      (AccountListBuilder()..update(updates))._build();

  _$AccountList._(
      {required this.groups, required this.totals, this.grandTotal, this.fx})
      : super._();
  @override
  AccountList rebuild(void Function(AccountListBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  AccountListBuilder toBuilder() => AccountListBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is AccountList &&
        groups == other.groups &&
        totals == other.totals &&
        grandTotal == other.grandTotal &&
        fx == other.fx;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, groups.hashCode);
    _$hash = $jc(_$hash, totals.hashCode);
    _$hash = $jc(_$hash, grandTotal.hashCode);
    _$hash = $jc(_$hash, fx.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'AccountList')
          ..add('groups', groups)
          ..add('totals', totals)
          ..add('grandTotal', grandTotal)
          ..add('fx', fx))
        .toString();
  }
}

class AccountListBuilder implements Builder<AccountList, AccountListBuilder> {
  _$AccountList? _$v;

  ListBuilder<AccountGroup>? _groups;
  ListBuilder<AccountGroup> get groups =>
      _$this._groups ??= ListBuilder<AccountGroup>();
  set groups(ListBuilder<AccountGroup>? groups) => _$this._groups = groups;

  ListBuilder<Money>? _totals;
  ListBuilder<Money> get totals => _$this._totals ??= ListBuilder<Money>();
  set totals(ListBuilder<Money>? totals) => _$this._totals = totals;

  MoneyBuilder? _grandTotal;
  MoneyBuilder get grandTotal => _$this._grandTotal ??= MoneyBuilder();
  set grandTotal(MoneyBuilder? grandTotal) => _$this._grandTotal = grandTotal;

  FxRefBuilder? _fx;
  FxRefBuilder get fx => _$this._fx ??= FxRefBuilder();
  set fx(FxRefBuilder? fx) => _$this._fx = fx;

  AccountListBuilder() {
    AccountList._defaults(this);
  }

  AccountListBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _groups = $v.groups.toBuilder();
      _totals = $v.totals.toBuilder();
      _grandTotal = $v.grandTotal?.toBuilder();
      _fx = $v.fx?.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(AccountList other) {
    _$v = other as _$AccountList;
  }

  @override
  void update(void Function(AccountListBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  AccountList build() => _build();

  _$AccountList _build() {
    _$AccountList _$result;
    try {
      _$result = _$v ??
          _$AccountList._(
            groups: groups.build(),
            totals: totals.build(),
            grandTotal: _grandTotal?.build(),
            fx: _fx?.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'groups';
        groups.build();
        _$failedField = 'totals';
        totals.build();
        _$failedField = 'grandTotal';
        _grandTotal?.build();
        _$failedField = 'fx';
        _fx?.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'AccountList', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
