// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'recurring_item_update.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$RecurringItemUpdate extends RecurringItemUpdate {
  @override
  final String? name;
  @override
  final int? amountMinor;
  @override
  final String? accountId;
  @override
  final String? envelopeId;
  @override
  final String? categoryId;
  @override
  final RecurringCycle? cycle;
  @override
  final Date? anchorDate;
  @override
  final String? note;
  @override
  final bool? isActive;

  factory _$RecurringItemUpdate(
          [void Function(RecurringItemUpdateBuilder)? updates]) =>
      (RecurringItemUpdateBuilder()..update(updates))._build();

  _$RecurringItemUpdate._(
      {this.name,
      this.amountMinor,
      this.accountId,
      this.envelopeId,
      this.categoryId,
      this.cycle,
      this.anchorDate,
      this.note,
      this.isActive})
      : super._();
  @override
  RecurringItemUpdate rebuild(
          void Function(RecurringItemUpdateBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  RecurringItemUpdateBuilder toBuilder() =>
      RecurringItemUpdateBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is RecurringItemUpdate &&
        name == other.name &&
        amountMinor == other.amountMinor &&
        accountId == other.accountId &&
        envelopeId == other.envelopeId &&
        categoryId == other.categoryId &&
        cycle == other.cycle &&
        anchorDate == other.anchorDate &&
        note == other.note &&
        isActive == other.isActive;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, name.hashCode);
    _$hash = $jc(_$hash, amountMinor.hashCode);
    _$hash = $jc(_$hash, accountId.hashCode);
    _$hash = $jc(_$hash, envelopeId.hashCode);
    _$hash = $jc(_$hash, categoryId.hashCode);
    _$hash = $jc(_$hash, cycle.hashCode);
    _$hash = $jc(_$hash, anchorDate.hashCode);
    _$hash = $jc(_$hash, note.hashCode);
    _$hash = $jc(_$hash, isActive.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'RecurringItemUpdate')
          ..add('name', name)
          ..add('amountMinor', amountMinor)
          ..add('accountId', accountId)
          ..add('envelopeId', envelopeId)
          ..add('categoryId', categoryId)
          ..add('cycle', cycle)
          ..add('anchorDate', anchorDate)
          ..add('note', note)
          ..add('isActive', isActive))
        .toString();
  }
}

class RecurringItemUpdateBuilder
    implements Builder<RecurringItemUpdate, RecurringItemUpdateBuilder> {
  _$RecurringItemUpdate? _$v;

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

  bool? _isActive;
  bool? get isActive => _$this._isActive;
  set isActive(bool? isActive) => _$this._isActive = isActive;

  RecurringItemUpdateBuilder() {
    RecurringItemUpdate._defaults(this);
  }

  RecurringItemUpdateBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _name = $v.name;
      _amountMinor = $v.amountMinor;
      _accountId = $v.accountId;
      _envelopeId = $v.envelopeId;
      _categoryId = $v.categoryId;
      _cycle = $v.cycle;
      _anchorDate = $v.anchorDate;
      _note = $v.note;
      _isActive = $v.isActive;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(RecurringItemUpdate other) {
    _$v = other as _$RecurringItemUpdate;
  }

  @override
  void update(void Function(RecurringItemUpdateBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  RecurringItemUpdate build() => _build();

  _$RecurringItemUpdate _build() {
    final _$result = _$v ??
        _$RecurringItemUpdate._(
          name: name,
          amountMinor: amountMinor,
          accountId: accountId,
          envelopeId: envelopeId,
          categoryId: categoryId,
          cycle: cycle,
          anchorDate: anchorDate,
          note: note,
          isActive: isActive,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
