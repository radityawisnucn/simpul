// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'wealth_pnl.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$WealthPnl extends WealthPnl {
  @override
  final Money amount;
  @override
  final String? pct;

  factory _$WealthPnl([void Function(WealthPnlBuilder)? updates]) =>
      (WealthPnlBuilder()..update(updates))._build();

  _$WealthPnl._({required this.amount, this.pct}) : super._();
  @override
  WealthPnl rebuild(void Function(WealthPnlBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  WealthPnlBuilder toBuilder() => WealthPnlBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is WealthPnl && amount == other.amount && pct == other.pct;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, amount.hashCode);
    _$hash = $jc(_$hash, pct.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'WealthPnl')
          ..add('amount', amount)
          ..add('pct', pct))
        .toString();
  }
}

class WealthPnlBuilder implements Builder<WealthPnl, WealthPnlBuilder> {
  _$WealthPnl? _$v;

  MoneyBuilder? _amount;
  MoneyBuilder get amount => _$this._amount ??= MoneyBuilder();
  set amount(MoneyBuilder? amount) => _$this._amount = amount;

  String? _pct;
  String? get pct => _$this._pct;
  set pct(String? pct) => _$this._pct = pct;

  WealthPnlBuilder() {
    WealthPnl._defaults(this);
  }

  WealthPnlBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _amount = $v.amount.toBuilder();
      _pct = $v.pct;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(WealthPnl other) {
    _$v = other as _$WealthPnl;
  }

  @override
  void update(void Function(WealthPnlBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  WealthPnl build() => _build();

  _$WealthPnl _build() {
    _$WealthPnl _$result;
    try {
      _$result = _$v ??
          _$WealthPnl._(
            amount: amount.build(),
            pct: pct,
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'amount';
        amount.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'WealthPnl', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
