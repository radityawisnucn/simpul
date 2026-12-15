// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'journal_result_balances.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$JournalResultBalances extends JournalResultBalances {
  @override
  final AccountBalance account;
  @override
  final CellBalance? cell;

  factory _$JournalResultBalances(
          [void Function(JournalResultBalancesBuilder)? updates]) =>
      (JournalResultBalancesBuilder()..update(updates))._build();

  _$JournalResultBalances._({required this.account, this.cell}) : super._();
  @override
  JournalResultBalances rebuild(
          void Function(JournalResultBalancesBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  JournalResultBalancesBuilder toBuilder() =>
      JournalResultBalancesBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is JournalResultBalances &&
        account == other.account &&
        cell == other.cell;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, account.hashCode);
    _$hash = $jc(_$hash, cell.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'JournalResultBalances')
          ..add('account', account)
          ..add('cell', cell))
        .toString();
  }
}

class JournalResultBalancesBuilder
    implements Builder<JournalResultBalances, JournalResultBalancesBuilder> {
  _$JournalResultBalances? _$v;

  AccountBalanceBuilder? _account;
  AccountBalanceBuilder get account =>
      _$this._account ??= AccountBalanceBuilder();
  set account(AccountBalanceBuilder? account) => _$this._account = account;

  CellBalanceBuilder? _cell;
  CellBalanceBuilder get cell => _$this._cell ??= CellBalanceBuilder();
  set cell(CellBalanceBuilder? cell) => _$this._cell = cell;

  JournalResultBalancesBuilder() {
    JournalResultBalances._defaults(this);
  }

  JournalResultBalancesBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _account = $v.account.toBuilder();
      _cell = $v.cell?.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(JournalResultBalances other) {
    _$v = other as _$JournalResultBalances;
  }

  @override
  void update(void Function(JournalResultBalancesBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  JournalResultBalances build() => _build();

  _$JournalResultBalances _build() {
    _$JournalResultBalances _$result;
    try {
      _$result = _$v ??
          _$JournalResultBalances._(
            account: account.build(),
            cell: _cell?.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'account';
        account.build();
        _$failedField = 'cell';
        _cell?.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'JournalResultBalances', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
