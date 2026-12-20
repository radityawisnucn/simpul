// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'expense_create.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$ExpenseCreate extends ExpenseCreate {
  @override
  final String accountId;
  @override
  final String? envelopeId;
  @override
  final int amountMinor;
  @override
  final DateTime occurredAt;
  @override
  final String? categoryId;
  @override
  final String? note;

  factory _$ExpenseCreate([void Function(ExpenseCreateBuilder)? updates]) =>
      (ExpenseCreateBuilder()..update(updates))._build();

  _$ExpenseCreate._(
      {required this.accountId,
      this.envelopeId,
      required this.amountMinor,
      required this.occurredAt,
      this.categoryId,
      this.note})
      : super._();
  @override
  ExpenseCreate rebuild(void Function(ExpenseCreateBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ExpenseCreateBuilder toBuilder() => ExpenseCreateBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ExpenseCreate &&
        accountId == other.accountId &&
        envelopeId == other.envelopeId &&
        amountMinor == other.amountMinor &&
        occurredAt == other.occurredAt &&
        categoryId == other.categoryId &&
        note == other.note;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, accountId.hashCode);
    _$hash = $jc(_$hash, envelopeId.hashCode);
    _$hash = $jc(_$hash, amountMinor.hashCode);
    _$hash = $jc(_$hash, occurredAt.hashCode);
    _$hash = $jc(_$hash, categoryId.hashCode);
    _$hash = $jc(_$hash, note.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'ExpenseCreate')
          ..add('accountId', accountId)
          ..add('envelopeId', envelopeId)
          ..add('amountMinor', amountMinor)
          ..add('occurredAt', occurredAt)
          ..add('categoryId', categoryId)
          ..add('note', note))
        .toString();
  }
}

class ExpenseCreateBuilder
    implements Builder<ExpenseCreate, ExpenseCreateBuilder> {
  _$ExpenseCreate? _$v;

  String? _accountId;
  String? get accountId => _$this._accountId;
  set accountId(String? accountId) => _$this._accountId = accountId;

  String? _envelopeId;
  String? get envelopeId => _$this._envelopeId;
  set envelopeId(String? envelopeId) => _$this._envelopeId = envelopeId;

  int? _amountMinor;
  int? get amountMinor => _$this._amountMinor;
  set amountMinor(int? amountMinor) => _$this._amountMinor = amountMinor;

  DateTime? _occurredAt;
  DateTime? get occurredAt => _$this._occurredAt;
  set occurredAt(DateTime? occurredAt) => _$this._occurredAt = occurredAt;

  String? _categoryId;
  String? get categoryId => _$this._categoryId;
  set categoryId(String? categoryId) => _$this._categoryId = categoryId;

  String? _note;
  String? get note => _$this._note;
  set note(String? note) => _$this._note = note;

  ExpenseCreateBuilder() {
    ExpenseCreate._defaults(this);
  }

  ExpenseCreateBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _accountId = $v.accountId;
      _envelopeId = $v.envelopeId;
      _amountMinor = $v.amountMinor;
      _occurredAt = $v.occurredAt;
      _categoryId = $v.categoryId;
      _note = $v.note;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(ExpenseCreate other) {
    _$v = other as _$ExpenseCreate;
  }

  @override
  void update(void Function(ExpenseCreateBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ExpenseCreate build() => _build();

  _$ExpenseCreate _build() {
    final _$result = _$v ??
        _$ExpenseCreate._(
          accountId: BuiltValueNullFieldError.checkNotNull(
              accountId, r'ExpenseCreate', 'accountId'),
          envelopeId: envelopeId,
          amountMinor: BuiltValueNullFieldError.checkNotNull(
              amountMinor, r'ExpenseCreate', 'amountMinor'),
          occurredAt: BuiltValueNullFieldError.checkNotNull(
              occurredAt, r'ExpenseCreate', 'occurredAt'),
          categoryId: categoryId,
          note: note,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
