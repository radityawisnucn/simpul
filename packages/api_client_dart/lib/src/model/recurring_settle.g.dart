// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'recurring_settle.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$RecurringSettle extends RecurringSettle {
  @override
  final int? amountMinor;
  @override
  final DateTime? occurredAt;

  factory _$RecurringSettle([void Function(RecurringSettleBuilder)? updates]) =>
      (RecurringSettleBuilder()..update(updates))._build();

  _$RecurringSettle._({this.amountMinor, this.occurredAt}) : super._();
  @override
  RecurringSettle rebuild(void Function(RecurringSettleBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  RecurringSettleBuilder toBuilder() => RecurringSettleBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is RecurringSettle &&
        amountMinor == other.amountMinor &&
        occurredAt == other.occurredAt;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, amountMinor.hashCode);
    _$hash = $jc(_$hash, occurredAt.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'RecurringSettle')
          ..add('amountMinor', amountMinor)
          ..add('occurredAt', occurredAt))
        .toString();
  }
}

class RecurringSettleBuilder
    implements Builder<RecurringSettle, RecurringSettleBuilder> {
  _$RecurringSettle? _$v;

  int? _amountMinor;
  int? get amountMinor => _$this._amountMinor;
  set amountMinor(int? amountMinor) => _$this._amountMinor = amountMinor;

  DateTime? _occurredAt;
  DateTime? get occurredAt => _$this._occurredAt;
  set occurredAt(DateTime? occurredAt) => _$this._occurredAt = occurredAt;

  RecurringSettleBuilder() {
    RecurringSettle._defaults(this);
  }

  RecurringSettleBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _amountMinor = $v.amountMinor;
      _occurredAt = $v.occurredAt;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(RecurringSettle other) {
    _$v = other as _$RecurringSettle;
  }

  @override
  void update(void Function(RecurringSettleBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  RecurringSettle build() => _build();

  _$RecurringSettle _build() {
    final _$result = _$v ??
        _$RecurringSettle._(
          amountMinor: amountMinor,
          occurredAt: occurredAt,
        );
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
