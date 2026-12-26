// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'envelope.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$Envelope extends Envelope {
  @override
  final String id;
  @override
  final String name;
  @override
  final bool isSystem;
  @override
  final String? kind;
  @override
  final String icon;
  @override
  final String color;
  @override
  final BudgetPeriod budgetPeriod;
  @override
  final int? budgetLimitMinor;
  @override
  final int? targetMinor;
  @override
  final Date? targetDate;
  @override
  final BuiltList<GoalPart> targetParts;
  @override
  final String? defaultCategoryId;
  @override
  final int sortOrder;
  @override
  final bool isArchived;
  @override
  final int version;
  @override
  final DateTime createdAt;
  @override
  final Money total;
  @override
  final bool overspent;
  @override
  final BudgetWindow window;
  @override
  final int spentMinor;
  @override
  final int? remainingMinor;
  @override
  final int? requiredPerPeriodMinor;
  @override
  final BuiltList<EnvelopeCell>? cells;

  factory _$Envelope([void Function(EnvelopeBuilder)? updates]) =>
      (EnvelopeBuilder()..update(updates))._build();

  _$Envelope._(
      {required this.id,
      required this.name,
      required this.isSystem,
      this.kind,
      required this.icon,
      required this.color,
      required this.budgetPeriod,
      this.budgetLimitMinor,
      this.targetMinor,
      this.targetDate,
      required this.targetParts,
      this.defaultCategoryId,
      required this.sortOrder,
      required this.isArchived,
      required this.version,
      required this.createdAt,
      required this.total,
      required this.overspent,
      required this.window,
      required this.spentMinor,
      this.remainingMinor,
      this.requiredPerPeriodMinor,
      this.cells})
      : super._();
  @override
  Envelope rebuild(void Function(EnvelopeBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  EnvelopeBuilder toBuilder() => EnvelopeBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is Envelope &&
        id == other.id &&
        name == other.name &&
        isSystem == other.isSystem &&
        kind == other.kind &&
        icon == other.icon &&
        color == other.color &&
        budgetPeriod == other.budgetPeriod &&
        budgetLimitMinor == other.budgetLimitMinor &&
        targetMinor == other.targetMinor &&
        targetDate == other.targetDate &&
        targetParts == other.targetParts &&
        defaultCategoryId == other.defaultCategoryId &&
        sortOrder == other.sortOrder &&
        isArchived == other.isArchived &&
        version == other.version &&
        createdAt == other.createdAt &&
        total == other.total &&
        overspent == other.overspent &&
        window == other.window &&
        spentMinor == other.spentMinor &&
        remainingMinor == other.remainingMinor &&
        requiredPerPeriodMinor == other.requiredPerPeriodMinor &&
        cells == other.cells;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, name.hashCode);
    _$hash = $jc(_$hash, isSystem.hashCode);
    _$hash = $jc(_$hash, kind.hashCode);
    _$hash = $jc(_$hash, icon.hashCode);
    _$hash = $jc(_$hash, color.hashCode);
    _$hash = $jc(_$hash, budgetPeriod.hashCode);
    _$hash = $jc(_$hash, budgetLimitMinor.hashCode);
    _$hash = $jc(_$hash, targetMinor.hashCode);
    _$hash = $jc(_$hash, targetDate.hashCode);
    _$hash = $jc(_$hash, targetParts.hashCode);
    _$hash = $jc(_$hash, defaultCategoryId.hashCode);
    _$hash = $jc(_$hash, sortOrder.hashCode);
    _$hash = $jc(_$hash, isArchived.hashCode);
    _$hash = $jc(_$hash, version.hashCode);
    _$hash = $jc(_$hash, createdAt.hashCode);
    _$hash = $jc(_$hash, total.hashCode);
    _$hash = $jc(_$hash, overspent.hashCode);
    _$hash = $jc(_$hash, window.hashCode);
    _$hash = $jc(_$hash, spentMinor.hashCode);
    _$hash = $jc(_$hash, remainingMinor.hashCode);
    _$hash = $jc(_$hash, requiredPerPeriodMinor.hashCode);
    _$hash = $jc(_$hash, cells.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'Envelope')
          ..add('id', id)
          ..add('name', name)
          ..add('isSystem', isSystem)
          ..add('kind', kind)
          ..add('icon', icon)
          ..add('color', color)
          ..add('budgetPeriod', budgetPeriod)
          ..add('budgetLimitMinor', budgetLimitMinor)
          ..add('targetMinor', targetMinor)
          ..add('targetDate', targetDate)
          ..add('targetParts', targetParts)
          ..add('defaultCategoryId', defaultCategoryId)
          ..add('sortOrder', sortOrder)
          ..add('isArchived', isArchived)
          ..add('version', version)
          ..add('createdAt', createdAt)
          ..add('total', total)
          ..add('overspent', overspent)
          ..add('window', window)
          ..add('spentMinor', spentMinor)
          ..add('remainingMinor', remainingMinor)
          ..add('requiredPerPeriodMinor', requiredPerPeriodMinor)
          ..add('cells', cells))
        .toString();
  }
}

class EnvelopeBuilder implements Builder<Envelope, EnvelopeBuilder> {
  _$Envelope? _$v;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  String? _name;
  String? get name => _$this._name;
  set name(String? name) => _$this._name = name;

  bool? _isSystem;
  bool? get isSystem => _$this._isSystem;
  set isSystem(bool? isSystem) => _$this._isSystem = isSystem;

  String? _kind;
  String? get kind => _$this._kind;
  set kind(String? kind) => _$this._kind = kind;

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

  String? _defaultCategoryId;
  String? get defaultCategoryId => _$this._defaultCategoryId;
  set defaultCategoryId(String? defaultCategoryId) =>
      _$this._defaultCategoryId = defaultCategoryId;

  int? _sortOrder;
  int? get sortOrder => _$this._sortOrder;
  set sortOrder(int? sortOrder) => _$this._sortOrder = sortOrder;

  bool? _isArchived;
  bool? get isArchived => _$this._isArchived;
  set isArchived(bool? isArchived) => _$this._isArchived = isArchived;

  int? _version;
  int? get version => _$this._version;
  set version(int? version) => _$this._version = version;

  DateTime? _createdAt;
  DateTime? get createdAt => _$this._createdAt;
  set createdAt(DateTime? createdAt) => _$this._createdAt = createdAt;

  MoneyBuilder? _total;
  MoneyBuilder get total => _$this._total ??= MoneyBuilder();
  set total(MoneyBuilder? total) => _$this._total = total;

  bool? _overspent;
  bool? get overspent => _$this._overspent;
  set overspent(bool? overspent) => _$this._overspent = overspent;

  BudgetWindowBuilder? _window;
  BudgetWindowBuilder get window => _$this._window ??= BudgetWindowBuilder();
  set window(BudgetWindowBuilder? window) => _$this._window = window;

  int? _spentMinor;
  int? get spentMinor => _$this._spentMinor;
  set spentMinor(int? spentMinor) => _$this._spentMinor = spentMinor;

  int? _remainingMinor;
  int? get remainingMinor => _$this._remainingMinor;
  set remainingMinor(int? remainingMinor) =>
      _$this._remainingMinor = remainingMinor;

  int? _requiredPerPeriodMinor;
  int? get requiredPerPeriodMinor => _$this._requiredPerPeriodMinor;
  set requiredPerPeriodMinor(int? requiredPerPeriodMinor) =>
      _$this._requiredPerPeriodMinor = requiredPerPeriodMinor;

  ListBuilder<EnvelopeCell>? _cells;
  ListBuilder<EnvelopeCell> get cells =>
      _$this._cells ??= ListBuilder<EnvelopeCell>();
  set cells(ListBuilder<EnvelopeCell>? cells) => _$this._cells = cells;

  EnvelopeBuilder() {
    Envelope._defaults(this);
  }

  EnvelopeBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _id = $v.id;
      _name = $v.name;
      _isSystem = $v.isSystem;
      _kind = $v.kind;
      _icon = $v.icon;
      _color = $v.color;
      _budgetPeriod = $v.budgetPeriod;
      _budgetLimitMinor = $v.budgetLimitMinor;
      _targetMinor = $v.targetMinor;
      _targetDate = $v.targetDate;
      _targetParts = $v.targetParts.toBuilder();
      _defaultCategoryId = $v.defaultCategoryId;
      _sortOrder = $v.sortOrder;
      _isArchived = $v.isArchived;
      _version = $v.version;
      _createdAt = $v.createdAt;
      _total = $v.total.toBuilder();
      _overspent = $v.overspent;
      _window = $v.window.toBuilder();
      _spentMinor = $v.spentMinor;
      _remainingMinor = $v.remainingMinor;
      _requiredPerPeriodMinor = $v.requiredPerPeriodMinor;
      _cells = $v.cells?.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(Envelope other) {
    _$v = other as _$Envelope;
  }

  @override
  void update(void Function(EnvelopeBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  Envelope build() => _build();

  _$Envelope _build() {
    _$Envelope _$result;
    try {
      _$result = _$v ??
          _$Envelope._(
            id: BuiltValueNullFieldError.checkNotNull(id, r'Envelope', 'id'),
            name: BuiltValueNullFieldError.checkNotNull(
                name, r'Envelope', 'name'),
            isSystem: BuiltValueNullFieldError.checkNotNull(
                isSystem, r'Envelope', 'isSystem'),
            kind: kind,
            icon: BuiltValueNullFieldError.checkNotNull(
                icon, r'Envelope', 'icon'),
            color: BuiltValueNullFieldError.checkNotNull(
                color, r'Envelope', 'color'),
            budgetPeriod: BuiltValueNullFieldError.checkNotNull(
                budgetPeriod, r'Envelope', 'budgetPeriod'),
            budgetLimitMinor: budgetLimitMinor,
            targetMinor: targetMinor,
            targetDate: targetDate,
            targetParts: targetParts.build(),
            defaultCategoryId: defaultCategoryId,
            sortOrder: BuiltValueNullFieldError.checkNotNull(
                sortOrder, r'Envelope', 'sortOrder'),
            isArchived: BuiltValueNullFieldError.checkNotNull(
                isArchived, r'Envelope', 'isArchived'),
            version: BuiltValueNullFieldError.checkNotNull(
                version, r'Envelope', 'version'),
            createdAt: BuiltValueNullFieldError.checkNotNull(
                createdAt, r'Envelope', 'createdAt'),
            total: total.build(),
            overspent: BuiltValueNullFieldError.checkNotNull(
                overspent, r'Envelope', 'overspent'),
            window: window.build(),
            spentMinor: BuiltValueNullFieldError.checkNotNull(
                spentMinor, r'Envelope', 'spentMinor'),
            remainingMinor: remainingMinor,
            requiredPerPeriodMinor: requiredPerPeriodMinor,
            cells: _cells?.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'targetParts';
        targetParts.build();

        _$failedField = 'total';
        total.build();

        _$failedField = 'window';
        window.build();

        _$failedField = 'cells';
        _cells?.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'Envelope', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
