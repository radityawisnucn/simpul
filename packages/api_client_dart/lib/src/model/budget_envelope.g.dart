// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'budget_envelope.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$BudgetEnvelope extends BudgetEnvelope {
  @override
  final String id;
  @override
  final String name;
  @override
  final EnvelopeKind kind;
  @override
  final int totalMinor;
  @override
  final BudgetWindow window;
  @override
  final int? limitMinor;
  @override
  final int spentMinor;
  @override
  final int? remainingMinor;
  @override
  final BuiltList<OverspentCell> overspentCells;
  @override
  final int? requiredPerPeriodMinor;

  factory _$BudgetEnvelope([void Function(BudgetEnvelopeBuilder)? updates]) =>
      (BudgetEnvelopeBuilder()..update(updates))._build();

  _$BudgetEnvelope._(
      {required this.id,
      required this.name,
      required this.kind,
      required this.totalMinor,
      required this.window,
      this.limitMinor,
      required this.spentMinor,
      this.remainingMinor,
      required this.overspentCells,
      this.requiredPerPeriodMinor})
      : super._();
  @override
  BudgetEnvelope rebuild(void Function(BudgetEnvelopeBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  BudgetEnvelopeBuilder toBuilder() => BudgetEnvelopeBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is BudgetEnvelope &&
        id == other.id &&
        name == other.name &&
        kind == other.kind &&
        totalMinor == other.totalMinor &&
        window == other.window &&
        limitMinor == other.limitMinor &&
        spentMinor == other.spentMinor &&
        remainingMinor == other.remainingMinor &&
        overspentCells == other.overspentCells &&
        requiredPerPeriodMinor == other.requiredPerPeriodMinor;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, id.hashCode);
    _$hash = $jc(_$hash, name.hashCode);
    _$hash = $jc(_$hash, kind.hashCode);
    _$hash = $jc(_$hash, totalMinor.hashCode);
    _$hash = $jc(_$hash, window.hashCode);
    _$hash = $jc(_$hash, limitMinor.hashCode);
    _$hash = $jc(_$hash, spentMinor.hashCode);
    _$hash = $jc(_$hash, remainingMinor.hashCode);
    _$hash = $jc(_$hash, overspentCells.hashCode);
    _$hash = $jc(_$hash, requiredPerPeriodMinor.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'BudgetEnvelope')
          ..add('id', id)
          ..add('name', name)
          ..add('kind', kind)
          ..add('totalMinor', totalMinor)
          ..add('window', window)
          ..add('limitMinor', limitMinor)
          ..add('spentMinor', spentMinor)
          ..add('remainingMinor', remainingMinor)
          ..add('overspentCells', overspentCells)
          ..add('requiredPerPeriodMinor', requiredPerPeriodMinor))
        .toString();
  }
}

class BudgetEnvelopeBuilder
    implements Builder<BudgetEnvelope, BudgetEnvelopeBuilder> {
  _$BudgetEnvelope? _$v;

  String? _id;
  String? get id => _$this._id;
  set id(String? id) => _$this._id = id;

  String? _name;
  String? get name => _$this._name;
  set name(String? name) => _$this._name = name;

  EnvelopeKind? _kind;
  EnvelopeKind? get kind => _$this._kind;
  set kind(EnvelopeKind? kind) => _$this._kind = kind;

  int? _totalMinor;
  int? get totalMinor => _$this._totalMinor;
  set totalMinor(int? totalMinor) => _$this._totalMinor = totalMinor;

  BudgetWindowBuilder? _window;
  BudgetWindowBuilder get window => _$this._window ??= BudgetWindowBuilder();
  set window(BudgetWindowBuilder? window) => _$this._window = window;

  int? _limitMinor;
  int? get limitMinor => _$this._limitMinor;
  set limitMinor(int? limitMinor) => _$this._limitMinor = limitMinor;

  int? _spentMinor;
  int? get spentMinor => _$this._spentMinor;
  set spentMinor(int? spentMinor) => _$this._spentMinor = spentMinor;

  int? _remainingMinor;
  int? get remainingMinor => _$this._remainingMinor;
  set remainingMinor(int? remainingMinor) =>
      _$this._remainingMinor = remainingMinor;

  ListBuilder<OverspentCell>? _overspentCells;
  ListBuilder<OverspentCell> get overspentCells =>
      _$this._overspentCells ??= ListBuilder<OverspentCell>();
  set overspentCells(ListBuilder<OverspentCell>? overspentCells) =>
      _$this._overspentCells = overspentCells;

  int? _requiredPerPeriodMinor;
  int? get requiredPerPeriodMinor => _$this._requiredPerPeriodMinor;
  set requiredPerPeriodMinor(int? requiredPerPeriodMinor) =>
      _$this._requiredPerPeriodMinor = requiredPerPeriodMinor;

  BudgetEnvelopeBuilder() {
    BudgetEnvelope._defaults(this);
  }

  BudgetEnvelopeBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _id = $v.id;
      _name = $v.name;
      _kind = $v.kind;
      _totalMinor = $v.totalMinor;
      _window = $v.window.toBuilder();
      _limitMinor = $v.limitMinor;
      _spentMinor = $v.spentMinor;
      _remainingMinor = $v.remainingMinor;
      _overspentCells = $v.overspentCells.toBuilder();
      _requiredPerPeriodMinor = $v.requiredPerPeriodMinor;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(BudgetEnvelope other) {
    _$v = other as _$BudgetEnvelope;
  }

  @override
  void update(void Function(BudgetEnvelopeBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  BudgetEnvelope build() => _build();

  _$BudgetEnvelope _build() {
    _$BudgetEnvelope _$result;
    try {
      _$result = _$v ??
          _$BudgetEnvelope._(
            id: BuiltValueNullFieldError.checkNotNull(
                id, r'BudgetEnvelope', 'id'),
            name: BuiltValueNullFieldError.checkNotNull(
                name, r'BudgetEnvelope', 'name'),
            kind: BuiltValueNullFieldError.checkNotNull(
                kind, r'BudgetEnvelope', 'kind'),
            totalMinor: BuiltValueNullFieldError.checkNotNull(
                totalMinor, r'BudgetEnvelope', 'totalMinor'),
            window: window.build(),
            limitMinor: limitMinor,
            spentMinor: BuiltValueNullFieldError.checkNotNull(
                spentMinor, r'BudgetEnvelope', 'spentMinor'),
            remainingMinor: remainingMinor,
            overspentCells: overspentCells.build(),
            requiredPerPeriodMinor: requiredPerPeriodMinor,
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'window';
        window.build();

        _$failedField = 'overspentCells';
        overspentCells.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'BudgetEnvelope', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
