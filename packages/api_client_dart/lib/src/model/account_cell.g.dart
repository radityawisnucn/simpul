// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'account_cell.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$AccountCell extends AccountCell {
  @override
  final String envelopeId;
  @override
  final Money balance;

  factory _$AccountCell([void Function(AccountCellBuilder)? updates]) =>
      (AccountCellBuilder()..update(updates))._build();

  _$AccountCell._({required this.envelopeId, required this.balance})
      : super._();
  @override
  AccountCell rebuild(void Function(AccountCellBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  AccountCellBuilder toBuilder() => AccountCellBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is AccountCell &&
        envelopeId == other.envelopeId &&
        balance == other.balance;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, envelopeId.hashCode);
    _$hash = $jc(_$hash, balance.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'AccountCell')
          ..add('envelopeId', envelopeId)
          ..add('balance', balance))
        .toString();
  }
}

class AccountCellBuilder implements Builder<AccountCell, AccountCellBuilder> {
  _$AccountCell? _$v;

  String? _envelopeId;
  String? get envelopeId => _$this._envelopeId;
  set envelopeId(String? envelopeId) => _$this._envelopeId = envelopeId;

  MoneyBuilder? _balance;
  MoneyBuilder get balance => _$this._balance ??= MoneyBuilder();
  set balance(MoneyBuilder? balance) => _$this._balance = balance;

  AccountCellBuilder() {
    AccountCell._defaults(this);
  }

  AccountCellBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _envelopeId = $v.envelopeId;
      _balance = $v.balance.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(AccountCell other) {
    _$v = other as _$AccountCell;
  }

  @override
  void update(void Function(AccountCellBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  AccountCell build() => _build();

  _$AccountCell _build() {
    _$AccountCell _$result;
    try {
      _$result = _$v ??
          _$AccountCell._(
            envelopeId: BuiltValueNullFieldError.checkNotNull(
                envelopeId, r'AccountCell', 'envelopeId'),
            balance: balance.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'balance';
        balance.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'AccountCell', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
