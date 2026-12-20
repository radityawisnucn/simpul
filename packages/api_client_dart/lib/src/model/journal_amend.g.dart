// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'journal_amend.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$JournalAmend extends JournalAmend {
  @override
  final String? accountId;
  @override
  final String? envelopeId;
  @override
  final BuiltList<AllocationLine>? lines;
  @override
  final String? fromAccountId;
  @override
  final String? fromEnvelopeId;
  @override
  final String? toAccountId;
  @override
  final String? toEnvelopeId;
  @override
  final int? amountInMinor;
  @override
  final int? amountMinor;
  @override
  final DateTime occurredAt;
  @override
  final String? categoryId;
  @override
  final String? note;

  factory _$JournalAmend([void Function(JournalAmendBuilder)? updates]) =>
      (JournalAmendBuilder()..update(updates))._build();

  _$JournalAmend._(
      {this.accountId,
      this.envelopeId,
      this.lines,
      this.fromAccountId,
      this.fromEnvelopeId,
      this.toAccountId,
      this.toEnvelopeId,
      this.amountInMinor,
      this.amountMinor,
      required this.occurredAt,
      this.categoryId,
      this.note})
      : super._();
  @override
  JournalAmend rebuild(void Function(JournalAmendBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  JournalAmendBuilder toBuilder() => JournalAmendBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is JournalAmend &&
        accountId == other.accountId &&
        envelopeId == other.envelopeId &&
        lines == other.lines &&
        fromAccountId == other.fromAccountId &&
        fromEnvelopeId == other.fromEnvelopeId &&
        toAccountId == other.toAccountId &&
        toEnvelopeId == other.toEnvelopeId &&
        amountInMinor == other.amountInMinor &&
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
    _$hash = $jc(_$hash, lines.hashCode);
    _$hash = $jc(_$hash, fromAccountId.hashCode);
    _$hash = $jc(_$hash, fromEnvelopeId.hashCode);
    _$hash = $jc(_$hash, toAccountId.hashCode);
    _$hash = $jc(_$hash, toEnvelopeId.hashCode);
    _$hash = $jc(_$hash, amountInMinor.hashCode);
    _$hash = $jc(_$hash, amountMinor.hashCode);
    _$hash = $jc(_$hash, occurredAt.hashCode);
    _$hash = $jc(_$hash, categoryId.hashCode);
    _$hash = $jc(_$hash, note.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'JournalAmend')
          ..add('accountId', accountId)
          ..add('envelopeId', envelopeId)
          ..add('lines', lines)
          ..add('fromAccountId', fromAccountId)
          ..add('fromEnvelopeId', fromEnvelopeId)
          ..add('toAccountId', toAccountId)
          ..add('toEnvelopeId', toEnvelopeId)
          ..add('amountInMinor', amountInMinor)
          ..add('amountMinor', amountMinor)
          ..add('occurredAt', occurredAt)
          ..add('categoryId', categoryId)
          ..add('note', note))
        .toString();
  }
}

class JournalAmendBuilder
    implements Builder<JournalAmend, JournalAmendBuilder> {
  _$JournalAmend? _$v;

  String? _accountId;
  String? get accountId => _$this._accountId;
  set accountId(String? accountId) => _$this._accountId = accountId;

  String? _envelopeId;
  String? get envelopeId => _$this._envelopeId;
  set envelopeId(String? envelopeId) => _$this._envelopeId = envelopeId;

  ListBuilder<AllocationLine>? _lines;
  ListBuilder<AllocationLine> get lines =>
      _$this._lines ??= ListBuilder<AllocationLine>();
  set lines(ListBuilder<AllocationLine>? lines) => _$this._lines = lines;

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

  int? _amountInMinor;
  int? get amountInMinor => _$this._amountInMinor;
  set amountInMinor(int? amountInMinor) =>
      _$this._amountInMinor = amountInMinor;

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

  JournalAmendBuilder() {
    JournalAmend._defaults(this);
  }

  JournalAmendBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _accountId = $v.accountId;
      _envelopeId = $v.envelopeId;
      _lines = $v.lines?.toBuilder();
      _fromAccountId = $v.fromAccountId;
      _fromEnvelopeId = $v.fromEnvelopeId;
      _toAccountId = $v.toAccountId;
      _toEnvelopeId = $v.toEnvelopeId;
      _amountInMinor = $v.amountInMinor;
      _amountMinor = $v.amountMinor;
      _occurredAt = $v.occurredAt;
      _categoryId = $v.categoryId;
      _note = $v.note;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(JournalAmend other) {
    _$v = other as _$JournalAmend;
  }

  @override
  void update(void Function(JournalAmendBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  JournalAmend build() => _build();

  _$JournalAmend _build() {
    _$JournalAmend _$result;
    try {
      _$result = _$v ??
          _$JournalAmend._(
            accountId: accountId,
            envelopeId: envelopeId,
            lines: _lines?.build(),
            fromAccountId: fromAccountId,
            fromEnvelopeId: fromEnvelopeId,
            toAccountId: toAccountId,
            toEnvelopeId: toEnvelopeId,
            amountInMinor: amountInMinor,
            amountMinor: amountMinor,
            occurredAt: BuiltValueNullFieldError.checkNotNull(
                occurredAt, r'JournalAmend', 'occurredAt'),
            categoryId: categoryId,
            note: note,
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'lines';
        _lines?.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'JournalAmend', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
