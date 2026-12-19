// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'allocation_create.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$AllocationCreate extends AllocationCreate {
  @override
  final String accountId;
  @override
  final DateTime? occurredAt;
  @override
  final BuiltList<AllocationLine> lines;

  factory _$AllocationCreate(
          [void Function(AllocationCreateBuilder)? updates]) =>
      (AllocationCreateBuilder()..update(updates))._build();

  _$AllocationCreate._(
      {required this.accountId, this.occurredAt, required this.lines})
      : super._();
  @override
  AllocationCreate rebuild(void Function(AllocationCreateBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  AllocationCreateBuilder toBuilder() =>
      AllocationCreateBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is AllocationCreate &&
        accountId == other.accountId &&
        occurredAt == other.occurredAt &&
        lines == other.lines;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, accountId.hashCode);
    _$hash = $jc(_$hash, occurredAt.hashCode);
    _$hash = $jc(_$hash, lines.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'AllocationCreate')
          ..add('accountId', accountId)
          ..add('occurredAt', occurredAt)
          ..add('lines', lines))
        .toString();
  }
}

class AllocationCreateBuilder
    implements Builder<AllocationCreate, AllocationCreateBuilder> {
  _$AllocationCreate? _$v;

  String? _accountId;
  String? get accountId => _$this._accountId;
  set accountId(String? accountId) => _$this._accountId = accountId;

  DateTime? _occurredAt;
  DateTime? get occurredAt => _$this._occurredAt;
  set occurredAt(DateTime? occurredAt) => _$this._occurredAt = occurredAt;

  ListBuilder<AllocationLine>? _lines;
  ListBuilder<AllocationLine> get lines =>
      _$this._lines ??= ListBuilder<AllocationLine>();
  set lines(ListBuilder<AllocationLine>? lines) => _$this._lines = lines;

  AllocationCreateBuilder() {
    AllocationCreate._defaults(this);
  }

  AllocationCreateBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _accountId = $v.accountId;
      _occurredAt = $v.occurredAt;
      _lines = $v.lines.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(AllocationCreate other) {
    _$v = other as _$AllocationCreate;
  }

  @override
  void update(void Function(AllocationCreateBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  AllocationCreate build() => _build();

  _$AllocationCreate _build() {
    _$AllocationCreate _$result;
    try {
      _$result = _$v ??
          _$AllocationCreate._(
            accountId: BuiltValueNullFieldError.checkNotNull(
                accountId, r'AllocationCreate', 'accountId'),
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
            r'AllocationCreate', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
