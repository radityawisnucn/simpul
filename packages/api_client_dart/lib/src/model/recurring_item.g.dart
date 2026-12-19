// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'recurring_item.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$RecurringItem extends RecurringItem {
  @override
  final String id;
  @override
  final RecurringKind kind;
  @override
  final String name;
  @override
  final int amountMinor;
  @override
  final Currency currency;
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
  final Date nextDueDate;
  @override
  final int? daysUntilDue;
  @override
  final int? monthlyEquivalentMinor;
  @override
  final bool isActive;
  @override
  final String? note;
  @override
  final DateTime? lastSettledAt;
  @override
  final DateTime createdAt;

  factory _$RecurringItem([void Function(RecurringItemBuilder)? updates]) =>
      (RecurringItemBuilder()..update(updates))._build();

  _$RecurringItem._(
      {required this.id,
      required this.kind,
      required this.name,
      required this.amountMinor,
      required this.currency,
      required this.accountId,
      this.envelopeId,
      this.categoryId,
      required this.cycle,
      required this.anchorDate,
      required this.nextDueDate,
      this.daysUntilDue,
      this.monthlyEquivalentMinor,
      required this.isActive,
      this.note,
      this.lastSettledAt,
      required this.createdAt})
      : super._();
  @override
  RecurringItem rebuild(void Function(RecurringItemBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  RecurringItemBuilder toBuilder() => RecurringItemBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is RecurringItem &&
        id == other.id &&
        kind == other.kind &&
        name == other.name &&
        amountMinor == other.amountMinor &&
        currency == other.currency &&
        accountId == other.accountId &&
        envelopeId == other.envelopeId &&
        categoryId == other.categoryId &&
        cycle == other.cycle &&
        anchorDate == other.anchorDate &&
        nextDueDate == other.nextDueDate &&
        daysUntilDue == other.daysUntilDue &&
        monthlyEquivalentMinor == other.monthlyEquivalentMinor &&
        isActive == other.isActive &&
        note == other.note &&
        lastSettledAt == other.lastSettledAt &&
        createdAt == other.createdAt;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, kind.hashCode);
    _$hash = $jc(_$hash, name.hashCode);
    _$hash = $jc(_$hash, amountMinor.hashCode);
    _$hash = $jc(_$hash, currency.hashCode);
    _$hash = $jc(_$hash, accountId.hashCode);
    _$hash = $jc(_$hash, envelopeId.hashCode);
    _$hash = $jc(_$hash, categoryId.hashCode);
    _$hash = $jc(_$hash, cycle.hashCode);
    _$hash = $jc(_$hash, anchorDate.hashCode);
    _$hash = $jc(_$hash, nextDueDate.hashCode);
    _$hash = $jc(_$hash, daysUntilDue.hashCode);
    _$hash = $jc(_$hash, monthlyEquivalentMinor.hashCode);
    _$hash = $jc(_$hash, isActive.hashCode);
    _$hash = $jc(_$hash, note.hashCode);
    _$hash = $jc(_$hash, lastSettledAt.hashCode);
    _$hash = $jc(_$hash, createdAt.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'RecurringItem')
          ..add('id', id)
          ..add('kind', kind)
          ..add('name', name)
          ..add('amountMinor', amountMinor)
          ..add('currency', currency)
          ..add('accountId', accountId)
          ..add('envelopeId', envelopeId)
          ..add('categoryId', categoryId)
          ..add('cycle', cycle)
          ..add('anchorDate', anchorDate)
          ..add('nextDueDate', nextDueDate)
          ..add('daysUntilDue', daysUntilDue)
          ..add('monthlyEquivalentMinor', monthlyEquivalentMinor)
          ..add('isActive', isActive)
          ..add('note', note)
          ..add('lastSettledAt', lastSettledAt)
          ..add('createdAt', createdAt))
        .toString();
  }
}

class RecurringItemBuilder
    implements Builder<RecurringItem, RecurringItemBuilder> {
  _$RecurringItem? _$v;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  RecurringKind? _kind;
  RecurringKind? get kind => _$this._kind;
  set kind(RecurringKind? kind) => _$this._kind = kind;

  String? _name;
  String? get name => _$this._name;
  set name(String? name) => _$this._name = name;

  int? _amountMinor;
  int? get amountMinor => _$this._amountMinor;
  set amountMinor(int? amountMinor) => _$this._amountMinor = amountMinor;

  Currency? _currency;
  Currency? get currency => _$this._currency;
  set currency(Currency? currency) => _$this._currency = currency;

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

  Date? _nextDueDate;
  Date? get nextDueDate => _$this._nextDueDate;
  set nextDueDate(Date? nextDueDate) => _$this._nextDueDate = nextDueDate;

  int? _daysUntilDue;
  int? get daysUntilDue => _$this._daysUntilDue;
  set daysUntilDue(int? daysUntilDue) => _$this._daysUntilDue = daysUntilDue;

  int? _monthlyEquivalentMinor;
  int? get monthlyEquivalentMinor => _$this._monthlyEquivalentMinor;
  set monthlyEquivalentMinor(int? monthlyEquivalentMinor) =>
      _$this._monthlyEquivalentMinor = monthlyEquivalentMinor;

  bool? _isActive;
  bool? get isActive => _$this._isActive;
  set isActive(bool? isActive) => _$this._isActive = isActive;

  String? _note;
  String? get note => _$this._note;
  set note(String? note) => _$this._note = note;

  DateTime? _lastSettledAt;
  DateTime? get lastSettledAt => _$this._lastSettledAt;
  set lastSettledAt(DateTime? lastSettledAt) =>
      _$this._lastSettledAt = lastSettledAt;

  DateTime? _createdAt;
  DateTime? get createdAt => _$this._createdAt;
  set createdAt(DateTime? createdAt) => _$this._createdAt = createdAt;

  RecurringItemBuilder() {
    RecurringItem._defaults(this);
  }

  RecurringItemBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _id = $v.id;
      _kind = $v.kind;
      _name = $v.name;
      _amountMinor = $v.amountMinor;
      _currency = $v.currency;
      _accountId = $v.accountId;
      _envelopeId = $v.envelopeId;
      _categoryId = $v.categoryId;
      _cycle = $v.cycle;
      _anchorDate = $v.anchorDate;
      _nextDueDate = $v.nextDueDate;
      _daysUntilDue = $v.daysUntilDue;
      _monthlyEquivalentMinor = $v.monthlyEquivalentMinor;
      _isActive = $v.isActive;
      _note = $v.note;
      _lastSettledAt = $v.lastSettledAt;
      _createdAt = $v.createdAt;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(RecurringItem other) {
    _$v = other as _$RecurringItem;
  }

  @override
  void update(void Function(RecurringItemBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  RecurringItem build() => _build();

  _$RecurringItem _build() {
    final _$result = _$v ??
        _$RecurringItem._(
          id: BuiltValueNullFieldError.checkNotNull(id, r'RecurringItem', 'id'),
          kind: BuiltValueNullFieldError.checkNotNull(
              kind, r'RecurringItem', 'kind'),
          name: BuiltValueNullFieldError.checkNotNull(
              name, r'RecurringItem', 'name'),
          amountMinor: BuiltValueNullFieldError.checkNotNull(
              amountMinor, r'RecurringItem', 'amountMinor'),
          currency: BuiltValueNullFieldError.checkNotNull(
              currency, r'RecurringItem', 'currency'),
          accountId: BuiltValueNullFieldError.checkNotNull(
              accountId, r'RecurringItem', 'accountId'),
          envelopeId: envelopeId,
          categoryId: categoryId,
          cycle: BuiltValueNullFieldError.checkNotNull(
              cycle, r'RecurringItem', 'cycle'),
          anchorDate: BuiltValueNullFieldError.checkNotNull(
              anchorDate, r'RecurringItem', 'anchorDate'),
          nextDueDate: BuiltValueNullFieldError.checkNotNull(
              nextDueDate, r'RecurringItem', 'nextDueDate'),
          daysUntilDue: daysUntilDue,
          monthlyEquivalentMinor: monthlyEquivalentMinor,
          isActive: BuiltValueNullFieldError.checkNotNull(
              isActive, r'RecurringItem', 'isActive'),
          note: note,
          lastSettledAt: lastSettledAt,
          createdAt: BuiltValueNullFieldError.checkNotNull(
              createdAt, r'RecurringItem', 'createdAt'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
