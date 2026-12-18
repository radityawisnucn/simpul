// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'transfer_result.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

const TransferResultWarningsEnum _$transferResultWarningsEnum_CELL_OVERSPENT =
    const TransferResultWarningsEnum._('CELL_OVERSPENT');
const TransferResultWarningsEnum
    _$transferResultWarningsEnum_FX_RATE_DEVIATION =
    const TransferResultWarningsEnum._('FX_RATE_DEVIATION');

TransferResultWarningsEnum _$transferResultWarningsEnumValueOf(String name) {
  switch (name) {
    case 'CELL_OVERSPENT':
      return _$transferResultWarningsEnum_CELL_OVERSPENT;
    case 'FX_RATE_DEVIATION':
      return _$transferResultWarningsEnum_FX_RATE_DEVIATION;
    default:
      throw ArgumentError(name);
  }
}

final BuiltSet<TransferResultWarningsEnum> _$transferResultWarningsEnumValues =
    BuiltSet<TransferResultWarningsEnum>(const <TransferResultWarningsEnum>[
  _$transferResultWarningsEnum_CELL_OVERSPENT,
  _$transferResultWarningsEnum_FX_RATE_DEVIATION,
]);

Serializer<TransferResultWarningsEnum> _$transferResultWarningsEnumSerializer =
    _$TransferResultWarningsEnumSerializer();

class _$TransferResultWarningsEnumSerializer
    implements PrimitiveSerializer<TransferResultWarningsEnum> {
  static const Map<String, Object> _toWire = const <String, Object>{
    'CELL_OVERSPENT': 'CELL_OVERSPENT',
    'FX_RATE_DEVIATION': 'FX_RATE_DEVIATION',
  };
  static const Map<Object, String> _fromWire = const <Object, String>{
    'CELL_OVERSPENT': 'CELL_OVERSPENT',
    'FX_RATE_DEVIATION': 'FX_RATE_DEVIATION',
  };

  @override
  final Iterable<Type> types = const <Type>[TransferResultWarningsEnum];
  @override
  final String wireName = 'TransferResultWarningsEnum';

  @override
  Object serialize(Serializers serializers, TransferResultWarningsEnum object,
          {FullType specifiedType = FullType.unspecified}) =>
      _toWire[object.name] ?? object.name;

  @override
  TransferResultWarningsEnum deserialize(
          Serializers serializers, Object serialized,
          {FullType specifiedType = FullType.unspecified}) =>
      TransferResultWarningsEnum.valueOf(
          _fromWire[serialized] ?? (serialized is String ? serialized : ''));
}

class _$TransferResult extends TransferResult {
  @override
  final Journal journal;
  @override
  final TransferResultBalances balances;
  @override
  final BuiltList<TransferResultWarningsEnum> warnings;
  @override
  final String? referenceRate;

  factory _$TransferResult([void Function(TransferResultBuilder)? updates]) =>
      (TransferResultBuilder()..update(updates))._build();

  _$TransferResult._(
      {required this.journal,
      required this.balances,
      required this.warnings,
      this.referenceRate})
      : super._();
  @override
  TransferResult rebuild(void Function(TransferResultBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  TransferResultBuilder toBuilder() => TransferResultBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is TransferResult &&
        journal == other.journal &&
        balances == other.balances &&
        warnings == other.warnings &&
        referenceRate == other.referenceRate;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, journal.hashCode);
    _$hash = $jc(_$hash, balances.hashCode);
    _$hash = $jc(_$hash, warnings.hashCode);
    _$hash = $jc(_$hash, referenceRate.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'TransferResult')
          ..add('journal', journal)
          ..add('balances', balances)
          ..add('warnings', warnings)
          ..add('referenceRate', referenceRate))
        .toString();
  }
}

class TransferResultBuilder
    implements Builder<TransferResult, TransferResultBuilder> {
  _$TransferResult? _$v;

  JournalBuilder? _journal;
  JournalBuilder get journal => _$this._journal ??= JournalBuilder();
  set journal(JournalBuilder? journal) => _$this._journal = journal;

  TransferResultBalancesBuilder? _balances;
  TransferResultBalancesBuilder get balances =>
      _$this._balances ??= TransferResultBalancesBuilder();
  set balances(TransferResultBalancesBuilder? balances) =>
      _$this._balances = balances;

  ListBuilder<TransferResultWarningsEnum>? _warnings;
  ListBuilder<TransferResultWarningsEnum> get warnings =>
      _$this._warnings ??= ListBuilder<TransferResultWarningsEnum>();
  set warnings(ListBuilder<TransferResultWarningsEnum>? warnings) =>
      _$this._warnings = warnings;

  String? _referenceRate;
  String? get referenceRate => _$this._referenceRate;
  set referenceRate(String? referenceRate) =>
      _$this._referenceRate = referenceRate;

  TransferResultBuilder() {
    TransferResult._defaults(this);
  }

  TransferResultBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _journal = $v.journal.toBuilder();
      _balances = $v.balances.toBuilder();
      _warnings = $v.warnings.toBuilder();
      _referenceRate = $v.referenceRate;
      _$v = null;
    }
    return this;
  }

  @override
  void replace(TransferResult other) {
    _$v = other as _$TransferResult;
  }

  @override
  void update(void Function(TransferResultBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  TransferResult build() => _build();

  _$TransferResult _build() {
    _$TransferResult _$result;
    try {
      _$result = _$v ??
          _$TransferResult._(
            journal: journal.build(),
            balances: balances.build(),
            warnings: warnings.build(),
            referenceRate: referenceRate,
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
            r'TransferResult', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
