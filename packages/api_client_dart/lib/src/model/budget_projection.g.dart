// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'budget_projection.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$BudgetProjection extends BudgetProjection {
  @override
  final int expectedLeftMinor;
  @override
  final int incomeDueMinor;
  @override
  final int billsDueMinor;

  factory _$BudgetProjection(
          [void Function(BudgetProjectionBuilder)? updates]) =>
      (BudgetProjectionBuilder()..update(updates))._build();

  _$BudgetProjection._(
      {required this.expectedLeftMinor,
      required this.incomeDueMinor,
      required this.billsDueMinor})
      : super._();
  @override
  BudgetProjection rebuild(void Function(BudgetProjectionBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  BudgetProjectionBuilder toBuilder() =>
      BudgetProjectionBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is BudgetProjection &&
        expectedLeftMinor == other.expectedLeftMinor &&
        incomeDueMinor == other.incomeDueMinor &&
        billsDueMinor == other.billsDueMinor;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, expectedLeftMinor.hashCode);
    _$hash = $jc(_$hash, incomeDueMinor.hashCode);
    _$hash = $jc(_$hash, billsDueMinor.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'BudgetProjection')
          ..add('expectedLeftMinor', expectedLeftMinor)
          ..add('incomeDueMinor', incomeDueMinor)
          ..add('billsDueMinor', billsDueMinor))
        .toString();
  }
}

class BudgetProjectionBuilder
    implements Builder<BudgetProjection, BudgetProjectionBuilder> {
  _$BudgetProjection? _$v;

  int? _expectedLeftMinor;
  int? get expectedLeftMinor => _$this._expectedLeftMinor;
  set expectedLeftMinor(int? expectedLeftMinor) =>
      _$this._expectedLeftMinor = expectedLeftMinor;

  int? _incomeDueMinor;
  int? get incomeDueMinor => _$this._incomeDueMinor;
  set incomeDueMinor(int? incomeDueMinor) =>
      _$this._incomeDueMinor = incomeDueMinor;

  int? _billsDueMinor;
  int? get billsDueMinor => _$this._billsDueMinor;
  set billsDueMinor(int? billsDueMinor) =>
      _$this._billsDueMinor = billsDueMinor;

  BudgetProjectionBuilder() {
    BudgetProjection._defaults(this);
  }

  BudgetProjectionBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _expectedLeftMinor = $v.expectedLeftMinor;
      _incomeDueMinor = $v.incomeDueMinor;
      _billsDueMinor = $v.billsDueMinor;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(BudgetProjection other) {
    _$v = other as _$BudgetProjection;
  }

  @override
  void update(void Function(BudgetProjectionBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  BudgetProjection build() => _build();

  _$BudgetProjection _build() {
    final _$result = _$v ??
        _$BudgetProjection._(
          expectedLeftMinor: BuiltValueNullFieldError.checkNotNull(
              expectedLeftMinor, r'BudgetProjection', 'expectedLeftMinor'),
          incomeDueMinor: BuiltValueNullFieldError.checkNotNull(
              incomeDueMinor, r'BudgetProjection', 'incomeDueMinor'),
          billsDueMinor: BuiltValueNullFieldError.checkNotNull(
              billsDueMinor, r'BudgetProjection', 'billsDueMinor'),
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
