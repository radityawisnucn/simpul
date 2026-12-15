// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'envelope_transfer_create.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$EnvelopeTransferCreate extends EnvelopeTransferCreate {
  @override
  final String accountId;
  @override
  final String fromEnvelopeId;
  @override
  final String toEnvelopeId;
  @override
  final int amountMinor;
  @override
  final DateTime occurredAt;
  @override
  final String? note;

  factory _$EnvelopeTransferCreate(
          [void Function(EnvelopeTransferCreateBuilder)? updates]) =>
      (EnvelopeTransferCreateBuilder()..update(updates))._build();

  _$EnvelopeTransferCreate._(
      {required this.accountId,
      required this.fromEnvelopeId,
      required this.toEnvelopeId,
      required this.amountMinor,
      required this.occurredAt,
      this.note})
      : super._();
  @override
  EnvelopeTransferCreate rebuild(
          void Function(EnvelopeTransferCreateBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  EnvelopeTransferCreateBuilder toBuilder() =>
      EnvelopeTransferCreateBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is EnvelopeTransferCreate &&
        accountId == other.accountId &&
        fromEnvelopeId == other.fromEnvelopeId &&
        toEnvelopeId == other.toEnvelopeId &&
        amountMinor == other.amountMinor &&
        occurredAt == other.occurredAt &&
        note == other.note;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, accountId.hashCode);
    _$hash = $jc(_$hash, fromEnvelopeId.hashCode);
    _$hash = $jc(_$hash, toEnvelopeId.hashCode);
    _$hash = $jc(_$hash, amountMinor.hashCode);
    _$hash = $jc(_$hash, occurredAt.hashCode);
    _$hash = $jc(_$hash, note.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'EnvelopeTransferCreate')
          ..add('accountId', accountId)
          ..add('fromEnvelopeId', fromEnvelopeId)
          ..add('toEnvelopeId', toEnvelopeId)
          ..add('amountMinor', amountMinor)
          ..add('occurredAt', occurredAt)
          ..add('note', note))
        .toString();
  }
}

class EnvelopeTransferCreateBuilder
    implements Builder<EnvelopeTransferCreate, EnvelopeTransferCreateBuilder> {
  _$EnvelopeTransferCreate? _$v;

  String? _accountId;
  String? get accountId => _$this._accountId;
  set accountId(String? accountId) => _$this._accountId = accountId;

  String? _fromEnvelopeId;
  String? get fromEnvelopeId => _$this._fromEnvelopeId;
  set fromEnvelopeId(String? fromEnvelopeId) =>
      _$this._fromEnvelopeId = fromEnvelopeId;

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

  EnvelopeTransferCreateBuilder() {
    EnvelopeTransferCreate._defaults(this);
  }

  EnvelopeTransferCreateBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _accountId = $v.accountId;
      _fromEnvelopeId = $v.fromEnvelopeId;
      _toEnvelopeId = $v.toEnvelopeId;
      _amountMinor = $v.amountMinor;
      _occurredAt = $v.occurredAt;
      _note = $v.note;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(EnvelopeTransferCreate other) {
    _$v = other as _$EnvelopeTransferCreate;
  }

  @override
  void update(void Function(EnvelopeTransferCreateBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  EnvelopeTransferCreate build() => _build();

  _$EnvelopeTransferCreate _build() {
    final _$result = _$v ??
        _$EnvelopeTransferCreate._(
          accountId: BuiltValueNullFieldError.checkNotNull(
              accountId, r'EnvelopeTransferCreate', 'accountId'),
          fromEnvelopeId: BuiltValueNullFieldError.checkNotNull(
              fromEnvelopeId, r'EnvelopeTransferCreate', 'fromEnvelopeId'),
          toEnvelopeId: BuiltValueNullFieldError.checkNotNull(
              toEnvelopeId, r'EnvelopeTransferCreate', 'toEnvelopeId'),
          amountMinor: BuiltValueNullFieldError.checkNotNull(
              amountMinor, r'EnvelopeTransferCreate', 'amountMinor'),
          occurredAt: BuiltValueNullFieldError.checkNotNull(
              occurredAt, r'EnvelopeTransferCreate', 'occurredAt'),
          note: note,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
