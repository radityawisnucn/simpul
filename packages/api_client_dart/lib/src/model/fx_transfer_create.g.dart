// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'fx_transfer_create.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$FxTransferCreate extends FxTransferCreate {
  @override
  final String fromAccountId;
  @override
  final String? fromEnvelopeId;
  @override
  final String toAccountId;
  @override
  final String? toEnvelopeId;
  @override
  final int amountOutMinor;
  @override
  final int amountInMinor;
  @override
  final DateTime occurredAt;
  @override
  final String? note;

  factory _$FxTransferCreate(
          [void Function(FxTransferCreateBuilder)? updates]) =>
      (FxTransferCreateBuilder()..update(updates))._build();

  _$FxTransferCreate._(
      {required this.fromAccountId,
      this.fromEnvelopeId,
      required this.toAccountId,
      this.toEnvelopeId,
      required this.amountOutMinor,
      required this.amountInMinor,
      required this.occurredAt,
      this.note})
      : super._();
  @override
  FxTransferCreate rebuild(void Function(FxTransferCreateBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  FxTransferCreateBuilder toBuilder() =>
      FxTransferCreateBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is FxTransferCreate &&
        fromAccountId == other.fromAccountId &&
        fromEnvelopeId == other.fromEnvelopeId &&
        toAccountId == other.toAccountId &&
        toEnvelopeId == other.toEnvelopeId &&
        amountOutMinor == other.amountOutMinor &&
        amountInMinor == other.amountInMinor &&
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
    _$hash = $jc(_$hash, amountOutMinor.hashCode);
    _$hash = $jc(_$hash, amountInMinor.hashCode);
    _$hash = $jc(_$hash, occurredAt.hashCode);
    _$hash = $jc(_$hash, note.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'FxTransferCreate')
          ..add('fromAccountId', fromAccountId)
          ..add('fromEnvelopeId', fromEnvelopeId)
          ..add('toAccountId', toAccountId)
          ..add('toEnvelopeId', toEnvelopeId)
          ..add('amountOutMinor', amountOutMinor)
          ..add('amountInMinor', amountInMinor)
          ..add('occurredAt', occurredAt)
          ..add('note', note))
        .toString();
  }
}

class FxTransferCreateBuilder
    implements Builder<FxTransferCreate, FxTransferCreateBuilder> {
  _$FxTransferCreate? _$v;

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

  int? _amountOutMinor;
  int? get amountOutMinor => _$this._amountOutMinor;
  set amountOutMinor(int? amountOutMinor) =>
      _$this._amountOutMinor = amountOutMinor;

  int? _amountInMinor;
  int? get amountInMinor => _$this._amountInMinor;
  set amountInMinor(int? amountInMinor) =>
      _$this._amountInMinor = amountInMinor;

  DateTime? _occurredAt;
  DateTime? get occurredAt => _$this._occurredAt;
  set occurredAt(DateTime? occurredAt) => _$this._occurredAt = occurredAt;

  String? _note;
  String? get note => _$this._note;
  set note(String? note) => _$this._note = note;

  FxTransferCreateBuilder() {
    FxTransferCreate._defaults(this);
  }

  FxTransferCreateBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _fromAccountId = $v.fromAccountId;
      _fromEnvelopeId = $v.fromEnvelopeId;
      _toAccountId = $v.toAccountId;
      _toEnvelopeId = $v.toEnvelopeId;
      _amountOutMinor = $v.amountOutMinor;
      _amountInMinor = $v.amountInMinor;
      _occurredAt = $v.occurredAt;
      _note = $v.note;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(FxTransferCreate other) {
    _$v = other as _$FxTransferCreate;
  }

  @override
  void update(void Function(FxTransferCreateBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  FxTransferCreate build() => _build();

  _$FxTransferCreate _build() {
    final _$result = _$v ??
        _$FxTransferCreate._(
          fromAccountId: BuiltValueNullFieldError.checkNotNull(
              fromAccountId, r'FxTransferCreate', 'fromAccountId'),
          fromEnvelopeId: fromEnvelopeId,
          toAccountId: BuiltValueNullFieldError.checkNotNull(
              toAccountId, r'FxTransferCreate', 'toAccountId'),
          toEnvelopeId: toEnvelopeId,
          amountOutMinor: BuiltValueNullFieldError.checkNotNull(
              amountOutMinor, r'FxTransferCreate', 'amountOutMinor'),
          amountInMinor: BuiltValueNullFieldError.checkNotNull(
              amountInMinor, r'FxTransferCreate', 'amountInMinor'),
          occurredAt: BuiltValueNullFieldError.checkNotNull(
              occurredAt, r'FxTransferCreate', 'occurredAt'),
          note: note,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
