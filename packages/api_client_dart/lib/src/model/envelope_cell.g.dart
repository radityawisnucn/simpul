// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'envelope_cell.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$EnvelopeCell extends EnvelopeCell {
  @override
  final String accountId;
  @override
  final Money balance;

  factory _$EnvelopeCell([void Function(EnvelopeCellBuilder)? updates]) =>
      (EnvelopeCellBuilder()..update(updates))._build();

  _$EnvelopeCell._({required this.accountId, required this.balance})
      : super._();
  @override
  EnvelopeCell rebuild(void Function(EnvelopeCellBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  EnvelopeCellBuilder toBuilder() => EnvelopeCellBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is EnvelopeCell &&
        accountId == other.accountId &&
        balance == other.balance;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, accountId.hashCode);
    _$hash = $jc(_$hash, balance.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'EnvelopeCell')
          ..add('accountId', accountId)
          ..add('balance', balance))
        .toString();
  }
}

class EnvelopeCellBuilder
    implements Builder<EnvelopeCell, EnvelopeCellBuilder> {
  _$EnvelopeCell? _$v;

  String? _accountId;
  String? get accountId => _$this._accountId;
  set accountId(String? accountId) => _$this._accountId = accountId;

  MoneyBuilder? _balance;
  MoneyBuilder get balance => _$this._balance ??= MoneyBuilder();
  set balance(MoneyBuilder? balance) => _$this._balance = balance;

  EnvelopeCellBuilder() {
    EnvelopeCell._defaults(this);
  }

  EnvelopeCellBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _accountId = $v.accountId;
      _balance = $v.balance.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(EnvelopeCell other) {
    _$v = other as _$EnvelopeCell;
  }

  @override
  void update(void Function(EnvelopeCellBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  EnvelopeCell build() => _build();

  _$EnvelopeCell _build() {
    _$EnvelopeCell _$result;
    try {
      _$result = _$v ??
          _$EnvelopeCell._(
            accountId: BuiltValueNullFieldError.checkNotNull(
                accountId, r'EnvelopeCell', 'accountId'),
            balance: balance.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'balance';
        balance.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'EnvelopeCell', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
