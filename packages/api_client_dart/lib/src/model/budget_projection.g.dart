// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'budget_projection.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$BudgetProjection extends BudgetProjection {
  @override
  final int expectedLeftMinor;

  factory _$BudgetProjection(
          [void Function(BudgetProjectionBuilder)? updates]) =>
      (BudgetProjectionBuilder()..update(updates))._build();

  _$BudgetProjection._({required this.expectedLeftMinor}) : super._();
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
        expectedLeftMinor == other.expectedLeftMinor;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, expectedLeftMinor.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'BudgetProjection')
          ..add('expectedLeftMinor', expectedLeftMinor))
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

  BudgetProjectionBuilder() {
    BudgetProjection._defaults(this);
  }

  BudgetProjectionBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _expectedLeftMinor = $v.expectedLeftMinor;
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
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
