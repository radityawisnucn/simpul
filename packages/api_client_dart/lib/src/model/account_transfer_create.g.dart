// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'account_transfer_create.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$AccountTransferCreate extends AccountTransferCreate {
  @override
  final String fromAccountId;
  @override
  final String? fromEnvelopeId;
  @override
  final String toAccountId;
  @override
  final String? toEnvelopeId;
  @override
  final int amountMinor;
  @override
  final DateTime occurredAt;
  @override
  final String? note;

  factory _$AccountTransferCreate(
          [void Function(AccountTransferCreateBuilder)? updates]) =>
      (AccountTransferCreateBuilder()..update(updates))._build();

  _$AccountTransferCreate._(
      {required this.fromAccountId,
      this.fromEnvelopeId,
      required this.toAccountId,
      this.toEnvelopeId,
      required this.amountMinor,
      required this.occurredAt,
      this.note})
      : super._();
  @override
  AccountTransferCreate rebuild(
          void Function(AccountTransferCreateBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  AccountTransferCreateBuilder toBuilder() =>
      AccountTransferCreateBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is AccountTransferCreate &&
        fromAccountId == other.fromAccountId &&
        fromEnvelopeId == other.fromEnvelopeId &&
        toAccountId == other.toAccountId &&
        toEnvelopeId == other.toEnvelopeId &&
        amountMinor == other.amountMinor &&
        occurredAt == other.occurredAt &&
        note == other.note;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, fromAccountId.hashCode);
    _$hash = $jc(_$hash, fromEnvelopeId.hashCode);
    _$hash = $jc(_$hash, toAccountId.hashCode);
    _$hash = $jc(_$hash, toEnvelopeId.hashCode);
    _$hash = $jc(_$hash, amountMinor.hashCode);
    _$hash = $jc(_$hash, occurredAt.hashCode);
    _$hash = $jc(_$hash, note.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'AccountTransferCreate')
          ..add('fromAccountId', fromAccountId)
          ..add('fromEnvelopeId', fromEnvelopeId)
          ..add('toAccountId', toAccountId)
          ..add('toEnvelopeId', toEnvelopeId)
          ..add('amountMinor', amountMinor)
          ..add('occurredAt', occurredAt)
          ..add('note', note))
        .toString();
  }
}

class AccountTransferCreateBuilder
    implements Builder<AccountTransferCreate, AccountTransferCreateBuilder> {
  _$AccountTransferCreate? _$v;

  String? _fromAccountId;
  String? get fromAccountId => _$this._fromAccountId;
  set fromAccountId(String? fromAccountId) =>
      _$this._fromAccountId = fromAccountId;

  String? _fromEnvelopeId;
  String? get fromEnvelopeId => _$this._fromEnvelopeId;
  set fromEnvelopeId(String? fromEnvelopeId) =>
      _$this._fromEnvelopeId = fromEnvelopeId;

  String? _toAccountId;
  String? get toAccountId => _$this._toAccountId;
  set toAccountId(String? toAccountId) => _$this._toAccountId = toAccountId;

  String? _toEnvelopeId;
  String? get toEnvelopeId => _$this._toEnvelopeId;
  set toEnvelopeId(String? toEnvelopeId) => _$this._toEnvelopeId = toEnvelopeId;

  int? _amountMinor;
  int? get amountMinor => _$this._amountMinor;
  set amountMinor(int? amountMinor) => _$this._amountMinor = amountMinor;

  DateTime? _occurredAt;
  DateTime? get occurredAt => _$this._occurredAt;
  set occurredAt(DateTime? occurredAt) => _$this._occurredAt = occurredAt;

  String? _note;
  String? get note => _$this._note;
  set note(String? note) => _$this._note = note;

  AccountTransferCreateBuilder() {
    AccountTransferCreate._defaults(this);
  }

  AccountTransferCreateBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _fromAccountId = $v.fromAccountId;
      _fromEnvelopeId = $v.fromEnvelopeId;
      _toAccountId = $v.toAccountId;
      _toEnvelopeId = $v.toEnvelopeId;
      _amountMinor = $v.amountMinor;
      _occurredAt = $v.occurredAt;
      _note = $v.note;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(AccountTransferCreate other) {
    _$v = other as _$AccountTransferCreate;
  }

  @override
  void update(void Function(AccountTransferCreateBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  AccountTransferCreate build() => _build();

  _$AccountTransferCreate _build() {
    final _$result = _$v ??
        _$AccountTransferCreate._(
          fromAccountId: BuiltValueNullFieldError.checkNotNull(
              fromAccountId, r'AccountTransferCreate', 'fromAccountId'),
          fromEnvelopeId: fromEnvelopeId,
          toAccountId: BuiltValueNullFieldError.checkNotNull(
              toAccountId, r'AccountTransferCreate', 'toAccountId'),
          toEnvelopeId: toEnvelopeId,
          amountMinor: BuiltValueNullFieldError.checkNotNull(
              amountMinor, r'AccountTransferCreate', 'amountMinor'),
          occurredAt: BuiltValueNullFieldError.checkNotNull(
              occurredAt, r'AccountTransferCreate', 'occurredAt'),
          note: note,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
