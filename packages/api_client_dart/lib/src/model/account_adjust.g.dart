// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'account_adjust.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$AccountAdjust extends AccountAdjust {
  @override
  final int balanceMinor;
  @override
  final String? note;

  factory _$AccountAdjust([void Function(AccountAdjustBuilder)? updates]) =>
      (AccountAdjustBuilder()..update(updates))._build();

  _$AccountAdjust._({required this.balanceMinor, this.note}) : super._();
  @override
  AccountAdjust rebuild(void Function(AccountAdjustBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  AccountAdjustBuilder toBuilder() => AccountAdjustBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is AccountAdjust &&
        balanceMinor == other.balanceMinor &&
        note == other.note;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, balanceMinor.hashCode);
    _$hash = $jc(_$hash, note.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'AccountAdjust')
          ..add('balanceMinor', balanceMinor)
          ..add('note', note))
        .toString();
  }
}

class AccountAdjustBuilder
    implements Builder<AccountAdjust, AccountAdjustBuilder> {
  _$AccountAdjust? _$v;

  int? _balanceMinor;
  int? get balanceMinor => _$this._balanceMinor;
  set balanceMinor(int? balanceMinor) => _$this._balanceMinor = balanceMinor;

  String? _note;
  String? get note => _$this._note;
  set note(String? note) => _$this._note = note;

  AccountAdjustBuilder() {
    AccountAdjust._defaults(this);
  }

  AccountAdjustBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _balanceMinor = $v.balanceMinor;
      _note = $v.note;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(AccountAdjust other) {
    _$v = other as _$AccountAdjust;
  }

  @override
  void update(void Function(AccountAdjustBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  AccountAdjust build() => _build();

  _$AccountAdjust _build() {
    final _$result = _$v ??
        _$AccountAdjust._(
          balanceMinor: BuiltValueNullFieldError.checkNotNull(
              balanceMinor, r'AccountAdjust', 'balanceMinor'),
          note: note,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
