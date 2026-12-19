// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'recurring_item_create.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$RecurringItemCreate extends RecurringItemCreate {
  @override
  final RecurringKind kind;
  @override
  final String name;
  @override
  final int amountMinor;
  @override
  final String accountId;
  @override
  final String? envelopeId;
  @override
  final String? categoryId;
  @override
  final RecurringCycle cycle;
  @override
  final Date anchorDate;
  @override
  final String? note;

  factory _$RecurringItemCreate(
          [void Function(RecurringItemCreateBuilder)? updates]) =>
      (RecurringItemCreateBuilder()..update(updates))._build();

  _$RecurringItemCreate._(
      {required this.kind,
      required this.name,
      required this.amountMinor,
      required this.accountId,
      this.envelopeId,
      this.categoryId,
      required this.cycle,
      required this.anchorDate,
      this.note})
      : super._();
  @override
  RecurringItemCreate rebuild(
          void Function(RecurringItemCreateBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  RecurringItemCreateBuilder toBuilder() =>
      RecurringItemCreateBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is RecurringItemCreate &&
        kind == other.kind &&
        name == other.name &&
        amountMinor == other.amountMinor &&
        accountId == other.accountId &&
        envelopeId == other.envelopeId &&
        categoryId == other.categoryId &&
        cycle == other.cycle &&
        anchorDate == other.anchorDate &&
        note == other.note;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, kind.hashCode);
    _$hash = $jc(_$hash, name.hashCode);
    _$hash = $jc(_$hash, amountMinor.hashCode);
    _$hash = $jc(_$hash, accountId.hashCode);
    _$hash = $jc(_$hash, envelopeId.hashCode);
    _$hash = $jc(_$hash, categoryId.hashCode);
    _$hash = $jc(_$hash, cycle.hashCode);
    _$hash = $jc(_$hash, anchorDate.hashCode);
    _$hash = $jc(_$hash, note.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'RecurringItemCreate')
          ..add('kind', kind)
          ..add('name', name)
          ..add('amountMinor', amountMinor)
          ..add('accountId', accountId)
          ..add('envelopeId', envelopeId)
          ..add('categoryId', categoryId)
          ..add('cycle', cycle)
          ..add('anchorDate', anchorDate)
          ..add('note', note))
        .toString();
  }
}

class RecurringItemCreateBuilder
    implements Builder<RecurringItemCreate, RecurringItemCreateBuilder> {
  _$RecurringItemCreate? _$v;

  RecurringKind? _kind;
  RecurringKind? get kind => _$this._kind;
  set kind(RecurringKind? kind) => _$this._kind = kind;

  String? _name;
  String? get name => _$this._name;
  set name(String? name) => _$this._name = name;

  int? _amountMinor;
  int? get amountMinor => _$this._amountMinor;
  set amountMinor(int? amountMinor) => _$this._amountMinor = amountMinor;

  String? _accountId;
  String? get accountId => _$this._accountId;
  set accountId(String? accountId) => _$this._accountId = accountId;

  String? _envelopeId;
  String? get envelopeId => _$this._envelopeId;
  set envelopeId(String? envelopeId) => _$this._envelopeId = envelopeId;

  String? _categoryId;
  String? get categoryId => _$this._categoryId;
  set categoryId(String? categoryId) => _$this._categoryId = categoryId;

  RecurringCycle? _cycle;
  RecurringCycle? get cycle => _$this._cycle;
  set cycle(RecurringCycle? cycle) => _$this._cycle = cycle;

  Date? _anchorDate;
  Date? get anchorDate => _$this._anchorDate;
  set anchorDate(Date? anchorDate) => _$this._anchorDate = anchorDate;

  String? _note;
  String? get note => _$this._note;
  set note(String? note) => _$this._note = note;

  RecurringItemCreateBuilder() {
    RecurringItemCreate._defaults(this);
  }

  RecurringItemCreateBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _kind = $v.kind;
      _name = $v.name;
      _amountMinor = $v.amountMinor;
      _accountId = $v.accountId;
      _envelopeId = $v.envelopeId;
      _categoryId = $v.categoryId;
      _cycle = $v.cycle;
      _anchorDate = $v.anchorDate;
      _note = $v.note;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(RecurringItemCreate other) {
    _$v = other as _$RecurringItemCreate;
  }

  @override
  void update(void Function(RecurringItemCreateBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  RecurringItemCreate build() => _build();

  _$RecurringItemCreate _build() {
    final _$result = _$v ??
        _$RecurringItemCreate._(
          kind: BuiltValueNullFieldError.checkNotNull(
              kind, r'RecurringItemCreate', 'kind'),
          name: BuiltValueNullFieldError.checkNotNull(
              name, r'RecurringItemCreate', 'name'),
          amountMinor: BuiltValueNullFieldError.checkNotNull(
              amountMinor, r'RecurringItemCreate', 'amountMinor'),
          accountId: BuiltValueNullFieldError.checkNotNull(
              accountId, r'RecurringItemCreate', 'accountId'),
          envelopeId: envelopeId,
          categoryId: categoryId,
          cycle: BuiltValueNullFieldError.checkNotNull(
              cycle, r'RecurringItemCreate', 'cycle'),
          anchorDate: BuiltValueNullFieldError.checkNotNull(
              anchorDate, r'RecurringItemCreate', 'anchorDate'),
          note: note,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
