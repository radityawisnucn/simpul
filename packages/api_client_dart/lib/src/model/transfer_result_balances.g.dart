// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'transfer_result_balances.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$TransferResultBalances extends TransferResultBalances {
  @override
  final BuiltList<AccountBalance> accounts;
  @override
  final BuiltList<CellBalance> cells;

  factory _$TransferResultBalances(
          [void Function(TransferResultBalancesBuilder)? updates]) =>
      (TransferResultBalancesBuilder()..update(updates))._build();

  _$TransferResultBalances._({required this.accounts, required this.cells})
      : super._();
  @override
  TransferResultBalances rebuild(
          void Function(TransferResultBalancesBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  TransferResultBalancesBuilder toBuilder() =>
      TransferResultBalancesBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is TransferResultBalances &&
        accounts == other.accounts &&
        cells == other.cells;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, accounts.hashCode);
    _$hash = $jc(_$hash, cells.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'TransferResultBalances')
          ..add('accounts', accounts)
          ..add('cells', cells))
        .toString();
  }
}

class TransferResultBalancesBuilder
    implements Builder<TransferResultBalances, TransferResultBalancesBuilder> {
  _$TransferResultBalances? _$v;

  ListBuilder<AccountBalance>? _accounts;
  ListBuilder<AccountBalance> get accounts =>
      _$this._accounts ??= ListBuilder<AccountBalance>();
  set accounts(ListBuilder<AccountBalance>? accounts) =>
      _$this._accounts = accounts;

  ListBuilder<CellBalance>? _cells;
  ListBuilder<CellBalance> get cells =>
      _$this._cells ??= ListBuilder<CellBalance>();
  set cells(ListBuilder<CellBalance>? cells) => _$this._cells = cells;

  TransferResultBalancesBuilder() {
    TransferResultBalances._defaults(this);
  }

  TransferResultBalancesBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _accounts = $v.accounts.toBuilder();
      _cells = $v.cells.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(TransferResultBalances other) {
    _$v = other as _$TransferResultBalances;
  }

  @override
  void update(void Function(TransferResultBalancesBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  TransferResultBalances build() => _build();

  _$TransferResultBalances _build() {
    _$TransferResultBalances _$result;
    try {
      _$result = _$v ??
          _$TransferResultBalances._(
            accounts: accounts.build(),
            cells: cells.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'accounts';
        accounts.build();
        _$failedField = 'cells';
        cells.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'TransferResultBalances', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
