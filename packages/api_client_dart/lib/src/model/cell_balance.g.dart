// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'cell_balance.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$CellBalance extends CellBalance {
  @override
  final String accountId;
  @override
  final String envelopeId;
  @override
  final int balanceMinor;

  factory _$CellBalance([void Function(CellBalanceBuilder)? updates]) =>
      (CellBalanceBuilder()..update(updates))._build();

  _$CellBalance._(
      {required this.accountId,
      required this.envelopeId,
      required this.balanceMinor})
      : super._();
  @override
  CellBalance rebuild(void Function(CellBalanceBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  CellBalanceBuilder toBuilder() => CellBalanceBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is CellBalance &&
        accountId == other.accountId &&
        envelopeId == other.envelopeId &&
        balanceMinor == other.balanceMinor;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, accountId.hashCode);
    _$hash = $jc(_$hash, envelopeId.hashCode);
    _$hash = $jc(_$hash, balanceMinor.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'CellBalance')
          ..add('accountId', accountId)
          ..add('envelopeId', envelopeId)
          ..add('balanceMinor', balanceMinor))
        .toString();
  }
}

class CellBalanceBuilder implements Builder<CellBalance, CellBalanceBuilder> {
  _$CellBalance? _$v;

  String? _accountId;
  String? get accountId => _$this._accountId;
  set accountId(String? accountId) => _$this._accountId = accountId;

  String? _envelopeId;
  String? get envelopeId => _$this._envelopeId;
  set envelopeId(String? envelopeId) => _$this._envelopeId = envelopeId;

  int? _balanceMinor;
  int? get balanceMinor => _$this._balanceMinor;
  set balanceMinor(int? balanceMinor) => _$this._balanceMinor = balanceMinor;

  CellBalanceBuilder() {
    CellBalance._defaults(this);
  }

  CellBalanceBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _accountId = $v.accountId;
      _envelopeId = $v.envelopeId;
      _balanceMinor = $v.balanceMinor;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(CellBalance other) {
    _$v = other as _$CellBalance;
  }

  @override
  void update(void Function(CellBalanceBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  CellBalance build() => _build();

  _$CellBalance _build() {
    final _$result = _$v ??
        _$CellBalance._(
          accountId: BuiltValueNullFieldError.checkNotNull(
              accountId, r'CellBalance', 'accountId'),
          envelopeId: BuiltValueNullFieldError.checkNotNull(
              envelopeId, r'CellBalance', 'envelopeId'),
          balanceMinor: BuiltValueNullFieldError.checkNotNull(
              balanceMinor, r'CellBalance', 'balanceMinor'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
