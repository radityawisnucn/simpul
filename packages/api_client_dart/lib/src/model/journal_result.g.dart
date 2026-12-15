// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'journal_result.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const JournalResultWarningsEnum _$journalResultWarningsEnum_CELL_OVERSPENT =
    const JournalResultWarningsEnum._('CELL_OVERSPENT');

JournalResultWarningsEnum _$journalResultWarningsEnumValueOf(String name) {
  switch (name) {
    case 'CELL_OVERSPENT':
      return _$journalResultWarningsEnum_CELL_OVERSPENT;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<JournalResultWarningsEnum> _$journalResultWarningsEnumValues =
    BuiltSet<JournalResultWarningsEnum>(const <JournalResultWarningsEnum>[
  _$journalResultWarningsEnum_CELL_OVERSPENT,
]);

Serializer<JournalResultWarningsEnum> _$journalResultWarningsEnumSerializer =
    _$JournalResultWarningsEnumSerializer();

class _$JournalResultWarningsEnumSerializer
    implements PrimitiveSerializer<JournalResultWarningsEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'CELL_OVERSPENT': 'CELL_OVERSPENT',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'CELL_OVERSPENT': 'CELL_OVERSPENT',
  };

  @override
  final Iterable<Type> types = const <Type>[JournalResultWarningsEnum];
  @override
  final String wireName = 'JournalResultWarningsEnum';

  @override
  Object serialize(Serializers serializers, JournalResultWarningsEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  JournalResultWarningsEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      JournalResultWarningsEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$JournalResult extends JournalResult {
  @override
  final Journal journal;
  @override
  final JournalResultBalances balances;
  @override
  final BuiltList<JournalResultWarningsEnum> warnings;

  factory _$JournalResult([void Function(JournalResultBuilder)? updates]) =>
      (JournalResultBuilder()..update(updates))._build();

  _$JournalResult._(
      {required this.journal, required this.balances, required this.warnings})
      : super._();
  @override
  JournalResult rebuild(void Function(JournalResultBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  JournalResultBuilder toBuilder() => JournalResultBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is JournalResult &&
        journal == other.journal &&
        balances == other.balances &&
        warnings == other.warnings;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, journal.hashCode);
    _$hash = $jc(_$hash, balances.hashCode);
    _$hash = $jc(_$hash, warnings.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'JournalResult')
          ..add('journal', journal)
          ..add('balances', balances)
          ..add('warnings', warnings))
        .toString();
  }
}

class JournalResultBuilder
    implements Builder<JournalResult, JournalResultBuilder> {
  _$JournalResult? _$v;

  JournalBuilder? _journal;
  JournalBuilder get journal => _$this._journal ??= JournalBuilder();
  set journal(JournalBuilder? journal) => _$this._journal = journal;

  JournalResultBalancesBuilder? _balances;
  JournalResultBalancesBuilder get balances =>
      _$this._balances ??= JournalResultBalancesBuilder();
  set balances(JournalResultBalancesBuilder? balances) =>
      _$this._balances = balances;

  ListBuilder<JournalResultWarningsEnum>? _warnings;
  ListBuilder<JournalResultWarningsEnum> get warnings =>
      _$this._warnings ??= ListBuilder<JournalResultWarningsEnum>();
  set warnings(ListBuilder<JournalResultWarningsEnum>? warnings) =>
      _$this._warnings = warnings;

  JournalResultBuilder() {
    JournalResult._defaults(this);
  }

  JournalResultBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _journal = $v.journal.toBuilder();
      _balances = $v.balances.toBuilder();
      _warnings = $v.warnings.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(JournalResult other) {
    _$v = other as _$JournalResult;
  }

  @override
  void update(void Function(JournalResultBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  JournalResult build() => _build();

  _$JournalResult _build() {
    _$JournalResult _$result;
    try {
      _$result = _$v ??
          _$JournalResult._(
            journal: journal.build(),
            balances: balances.build(),
            warnings: warnings.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'journal';
        journal.build();
        _$failedField = 'balances';
        balances.build();
        _$failedField = 'warnings';
        warnings.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'JournalResult', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
