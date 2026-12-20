// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'reconcile_result.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$ReconcileResult extends ReconcileResult {
  @override
  final bool ok;
  @override
  final BuiltMap<String, BuiltList<String>> violations;

  factory _$ReconcileResult([void Function(ReconcileResultBuilder)? updates]) =>
      (ReconcileResultBuilder()..update(updates))._build();

  _$ReconcileResult._({required this.ok, required this.violations}) : super._();
  @override
  ReconcileResult rebuild(void Function(ReconcileResultBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  ReconcileResultBuilder toBuilder() => ReconcileResultBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is ReconcileResult &&
        ok == other.ok &&
        violations == other.violations;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, ok.hashCode);
    _$hash = $jc(_$hash, violations.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'ReconcileResult')
          ..add('ok', ok)
          ..add('violations', violations))
        .toString();
  }
}

class ReconcileResultBuilder
    implements Builder<ReconcileResult, ReconcileResultBuilder> {
  _$ReconcileResult? _$v;

  bool? _ok;
  bool? get ok => _$this._ok;
  set ok(bool? ok) => _$this._ok = ok;

  MapBuilder<String, BuiltList<String>>? _violations;
  MapBuilder<String, BuiltList<String>> get violations =>
      _$this._violations ??= MapBuilder<String, BuiltList<String>>();
  set violations(MapBuilder<String, BuiltList<String>>? violations) =>
      _$this._violations = violations;

  ReconcileResultBuilder() {
    ReconcileResult._defaults(this);
  }

  ReconcileResultBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _ok = $v.ok;
      _violations = $v.violations.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(ReconcileResult other) {
    _$v = other as _$ReconcileResult;
  }

  @override
  void update(void Function(ReconcileResultBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  ReconcileResult build() => _build();

  _$ReconcileResult _build() {
    _$ReconcileResult _$result;
    try {
      _$result = _$v ??
          _$ReconcileResult._(
            ok: BuiltValueNullFieldError.checkNotNull(
                ok, r'ReconcileResult', 'ok'),
            violations: violations.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'violations';
        violations.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'ReconcileResult', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
