// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'last_allocation.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$LastAllocation extends LastAllocation {
  @override
  final String? journalId;
  @override
  final DateTime? occurredAt;
  @override
  final BuiltList<AllocationLine> lines;

  factory _$LastAllocation([void Function(LastAllocationBuilder)? updates]) =>
      (LastAllocationBuilder()..update(updates))._build();

  _$LastAllocation._({this.journalId, this.occurredAt, required this.lines})
      : super._();
  @override
  LastAllocation rebuild(void Function(LastAllocationBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  LastAllocationBuilder toBuilder() => LastAllocationBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is LastAllocation &&
        journalId == other.journalId &&
        occurredAt == other.occurredAt &&
        lines == other.lines;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, journalId.hashCode);
    _$hash = $jc(_$hash, occurredAt.hashCode);
    _$hash = $jc(_$hash, lines.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'LastAllocation')
          ..add('journalId', journalId)
          ..add('occurredAt', occurredAt)
          ..add('lines', lines))
        .toString();
  }
}

class LastAllocationBuilder
    implements Builder<LastAllocation, LastAllocationBuilder> {
  _$LastAllocation? _$v;

  String? _journalId;
  String? get journalId => _$this._journalId;
  set journalId(String? journalId) => _$this._journalId = journalId;

  DateTime? _occurredAt;
  DateTime? get occurredAt => _$this._occurredAt;
  set occurredAt(DateTime? occurredAt) => _$this._occurredAt = occurredAt;

  ListBuilder<AllocationLine>? _lines;
  ListBuilder<AllocationLine> get lines =>
      _$this._lines ??= ListBuilder<AllocationLine>();
  set lines(ListBuilder<AllocationLine>? lines) => _$this._lines = lines;

  LastAllocationBuilder() {
    LastAllocation._defaults(this);
  }

  LastAllocationBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _journalId = $v.journalId;
      _occurredAt = $v.occurredAt;
      _lines = $v.lines.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(LastAllocation other) {
    _$v = other as _$LastAllocation;
  }

  @override
  void update(void Function(LastAllocationBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  LastAllocation build() => _build();

  _$LastAllocation _build() {
    _$LastAllocation _$result;
    try {
      _$result = _$v ??
          _$LastAllocation._(
            journalId: journalId,
            occurredAt: occurredAt,
            lines: lines.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'lines';
        lines.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'LastAllocation', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
