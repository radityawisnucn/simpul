// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'overspent_cell.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$OverspentCell extends OverspentCell {
  @override
  final String accountId;
  @override
  final int balanceMinor;

  factory _$OverspentCell([void Function(OverspentCellBuilder)? updates]) =>
      (OverspentCellBuilder()..update(updates))._build();

  _$OverspentCell._({required this.accountId, required this.balanceMinor})
      : super._();
  @override
  OverspentCell rebuild(void Function(OverspentCellBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  OverspentCellBuilder toBuilder() => OverspentCellBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is OverspentCell &&
        accountId == other.accountId &&
        balanceMinor == other.balanceMinor;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, accountId.hashCode);
    _$hash = $jc(_$hash, balanceMinor.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'OverspentCell')
          ..add('accountId', accountId)
          ..add('balanceMinor', balanceMinor))
        .toString();
  }
}

class OverspentCellBuilder
    implements Builder<OverspentCell, OverspentCellBuilder> {
  _$OverspentCell? _$v;

  String? _accountId;
  String? get accountId => _$this._accountId;
  set accountId(String? accountId) => _$this._accountId = accountId;

  int? _balanceMinor;
  int? get balanceMinor => _$this._balanceMinor;
  set balanceMinor(int? balanceMinor) => _$this._balanceMinor = balanceMinor;

  OverspentCellBuilder() {
    OverspentCell._defaults(this);
  }

  OverspentCellBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _accountId = $v.accountId;
      _balanceMinor = $v.balanceMinor;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(OverspentCell other) {
    _$v = other as _$OverspentCell;
  }

  @override
  void update(void Function(OverspentCellBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  OverspentCell build() => _build();

  _$OverspentCell _build() {
    final _$result = _$v ??
        _$OverspentCell._(
          accountId: BuiltValueNullFieldError.checkNotNull(
              accountId, r'OverspentCell', 'accountId'),
          balanceMinor: BuiltValueNullFieldError.checkNotNull(
              balanceMinor, r'OverspentCell', 'balanceMinor'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
