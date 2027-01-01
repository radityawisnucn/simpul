// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'envelope_update.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$EnvelopeUpdate extends EnvelopeUpdate {
  @override
  final int version;
  @override
  final String? name;
  @override
  final EnvelopeKind? kind;
  @override
  final String? icon;
  @override
  final String? color;
  @override
  final BudgetPeriod? budgetPeriod;
  @override
  final int? budgetLimitMinor;
  @override
  final int? targetMinor;
  @override
  final Date? targetDate;
  @override
  final BuiltList<GoalPart>? targetParts;
  @override
  final int? sortOrder;
  @override
  final String? defaultCategoryId;

  factory _$EnvelopeUpdate([void Function(EnvelopeUpdateBuilder)? updates]) =>
      (EnvelopeUpdateBuilder()..update(updates))._build();

  _$EnvelopeUpdate._(
      {required this.version,
      this.name,
      this.kind,
      this.icon,
      this.color,
      this.budgetPeriod,
      this.budgetLimitMinor,
      this.targetMinor,
      this.targetDate,
      this.targetParts,
      this.sortOrder,
      this.defaultCategoryId})
      : super._();
  @override
  EnvelopeUpdate rebuild(void Function(EnvelopeUpdateBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  EnvelopeUpdateBuilder toBuilder() => EnvelopeUpdateBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is EnvelopeUpdate &&
        version == other.version &&
        name == other.name &&
        kind == other.kind &&
        icon == other.icon &&
        color == other.color &&
        budgetPeriod == other.budgetPeriod &&
        budgetLimitMinor == other.budgetLimitMinor &&
        targetMinor == other.targetMinor &&
        targetDate == other.targetDate &&
        targetParts == other.targetParts &&
        sortOrder == other.sortOrder &&
        defaultCategoryId == other.defaultCategoryId;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, version.hashCode);
    _$hash = $jc(_$hash, name.hashCode);
    _$hash = $jc(_$hash, kind.hashCode);
    _$hash = $jc(_$hash, icon.hashCode);
    _$hash = $jc(_$hash, color.hashCode);
    _$hash = $jc(_$hash, budgetPeriod.hashCode);
    _$hash = $jc(_$hash, budgetLimitMinor.hashCode);
    _$hash = $jc(_$hash, targetMinor.hashCode);
    _$hash = $jc(_$hash, targetDate.hashCode);
    _$hash = $jc(_$hash, targetParts.hashCode);
    _$hash = $jc(_$hash, sortOrder.hashCode);
    _$hash = $jc(_$hash, defaultCategoryId.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'EnvelopeUpdate')
          ..add('version', version)
          ..add('name', name)
          ..add('kind', kind)
          ..add('icon', icon)
          ..add('color', color)
          ..add('budgetPeriod', budgetPeriod)
          ..add('budgetLimitMinor', budgetLimitMinor)
          ..add('targetMinor', targetMinor)
          ..add('targetDate', targetDate)
          ..add('targetParts', targetParts)
          ..add('sortOrder', sortOrder)
          ..add('defaultCategoryId', defaultCategoryId))
        .toString();
  }
}

class EnvelopeUpdateBuilder
    implements Builder<EnvelopeUpdate, EnvelopeUpdateBuilder> {
  _$EnvelopeUpdate? _$v;

  int? _version;
  int? get version => _$this._version;
  set version(int? version) => _$this._version = version;

  String? _name;
  String? get name => _$this._name;
  set name(String? name) => _$this._name = name;

  EnvelopeKind? _kind;
  EnvelopeKind? get kind => _$this._kind;
  set kind(EnvelopeKind? kind) => _$this._kind = kind;

  String? _icon;
  String? get icon => _$this._icon;
  set icon(String? icon) => _$this._icon = icon;

  String? _color;
  String? get color => _$this._color;
  set color(String? color) => _$this._color = color;

  BudgetPeriod? _budgetPeriod;
  BudgetPeriod? get budgetPeriod => _$this._budgetPeriod;
  set budgetPeriod(BudgetPeriod? budgetPeriod) =>
      _$this._budgetPeriod = budgetPeriod;

  int? _budgetLimitMinor;
  int? get budgetLimitMinor => _$this._budgetLimitMinor;
  set budgetLimitMinor(int? budgetLimitMinor) =>
      _$this._budgetLimitMinor = budgetLimitMinor;

  int? _targetMinor;
  int? get targetMinor => _$this._targetMinor;
  set targetMinor(int? targetMinor) => _$this._targetMinor = targetMinor;

  Date? _targetDate;
  Date? get targetDate => _$this._targetDate;
  set targetDate(Date? targetDate) => _$this._targetDate = targetDate;

  ListBuilder<GoalPart>? _targetParts;
  ListBuilder<GoalPart> get targetParts =>
      _$this._targetParts ??= ListBuilder<GoalPart>();
  set targetParts(ListBuilder<GoalPart>? targetParts) =>
      _$this._targetParts = targetParts;

  int? _sortOrder;
  int? get sortOrder => _$this._sortOrder;
  set sortOrder(int? sortOrder) => _$this._sortOrder = sortOrder;

  String? _defaultCategoryId;
  String? get defaultCategoryId => _$this._defaultCategoryId;
  set defaultCategoryId(String? defaultCategoryId) =>
      _$this._defaultCategoryId = defaultCategoryId;

  EnvelopeUpdateBuilder() {
    EnvelopeUpdate._defaults(this);
  }

  EnvelopeUpdateBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _version = $v.version;
      _name = $v.name;
      _kind = $v.kind;
      _icon = $v.icon;
      _color = $v.color;
      _budgetPeriod = $v.budgetPeriod;
      _budgetLimitMinor = $v.budgetLimitMinor;
      _targetMinor = $v.targetMinor;
      _targetDate = $v.targetDate;
      _targetParts = $v.targetParts?.toBuilder();
      _sortOrder = $v.sortOrder;
      _defaultCategoryId = $v.defaultCategoryId;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(EnvelopeUpdate other) {
    _$v = other as _$EnvelopeUpdate;
  }

  @override
  void update(void Function(EnvelopeUpdateBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  EnvelopeUpdate build() => _build();

  _$EnvelopeUpdate _build() {
    _$EnvelopeUpdate _$result;
    try {
      _$result = _$v ??
          _$EnvelopeUpdate._(
            version: BuiltValueNullFieldError.checkNotNull(
                version, r'EnvelopeUpdate', 'version'),
            name: name,
            kind: kind,
            icon: icon,
            color: color,
            budgetPeriod: budgetPeriod,
            budgetLimitMinor: budgetLimitMinor,
            targetMinor: targetMinor,
            targetDate: targetDate,
            targetParts: _targetParts?.build(),
            sortOrder: sortOrder,
            defaultCategoryId: defaultCategoryId,
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'targetParts';
        _targetParts?.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'EnvelopeUpdate', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
