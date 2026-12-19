// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'income_create.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$IncomeCreate extends IncomeCreate {
  @override
  final String accountId;
  @override
  final int amountMinor;
  @override
  final DateTime occurredAt;
  @override
  final String? categoryId;
  @override
  final String? note;

  factory _$IncomeCreate([void Function(IncomeCreateBuilder)? updates]) =>
      (IncomeCreateBuilder()..update(updates))._build();

  _$IncomeCreate._(
      {required this.accountId,
      required this.amountMinor,
      required this.occurredAt,
      this.categoryId,
      this.note})
      : super._();
  @override
  IncomeCreate rebuild(void Function(IncomeCreateBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  IncomeCreateBuilder toBuilder() => IncomeCreateBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is IncomeCreate &&
        accountId == other.accountId &&
        amountMinor == other.amountMinor &&
        occurredAt == other.occurredAt &&
        categoryId == other.categoryId &&
        note == other.note;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, accountId.hashCode);
    _$hash = $jc(_$hash, amountMinor.hashCode);
    _$hash = $jc(_$hash, occurredAt.hashCode);
    _$hash = $jc(_$hash, categoryId.hashCode);
    _$hash = $jc(_$hash, note.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'IncomeCreate')
          ..add('accountId', accountId)
          ..add('amountMinor', amountMinor)
          ..add('occurredAt', occurredAt)
          ..add('categoryId', categoryId)
          ..add('note', note))
        .toString();
  }
}

class IncomeCreateBuilder
    implements Builder<IncomeCreate, IncomeCreateBuilder> {
  _$IncomeCreate? _$v;

  String? _accountId;
  String? get accountId => _$this._accountId;
  set accountId(String? accountId) => _$this._accountId = accountId;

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

  IncomeCreateBuilder() {
    IncomeCreate._defaults(this);
  }

  IncomeCreateBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _accountId = $v.accountId;
      _amountMinor = $v.amountMinor;
      _occurredAt = $v.occurredAt;
      _categoryId = $v.categoryId;
      _note = $v.note;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(IncomeCreate other) {
    _$v = other as _$IncomeCreate;
  }

  @override
  void update(void Function(IncomeCreateBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  IncomeCreate build() => _build();

  _$IncomeCreate _build() {
    final _$result = _$v ??
        _$IncomeCreate._(
          accountId: BuiltValueNullFieldError.checkNotNull(
              accountId, r'IncomeCreate', 'accountId'),
          amountMinor: BuiltValueNullFieldError.checkNotNull(
              amountMinor, r'IncomeCreate', 'amountMinor'),
          occurredAt: BuiltValueNullFieldError.checkNotNull(
              occurredAt, r'IncomeCreate', 'occurredAt'),
          categoryId: categoryId,
          note: note,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
