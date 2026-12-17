// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'current_budget.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$CurrentBudget extends CurrentBudget {
  @override
  final IncomePeriod period;
  @override
  final Currency currency;
  @override
  final int freeFundsTotalMinor;
  @override
  final int safeToSpendPerDayMinor;
  @override
  final BudgetProjection projection;
  @override
  final BuiltList<BudgetEnvelope> envelopes;

  factory _$CurrentBudget([void Function(CurrentBudgetBuilder)? updates]) =>
      (CurrentBudgetBuilder()..update(updates))._build();

  _$CurrentBudget._(
      {required this.period,
      required this.currency,
      required this.freeFundsTotalMinor,
      required this.safeToSpendPerDayMinor,
      required this.projection,
      required this.envelopes})
      : super._();
  @override
  CurrentBudget rebuild(void Function(CurrentBudgetBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  CurrentBudgetBuilder toBuilder() => CurrentBudgetBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is CurrentBudget &&
        period == other.period &&
        currency == other.currency &&
        freeFundsTotalMinor == other.freeFundsTotalMinor &&
        safeToSpendPerDayMinor == other.safeToSpendPerDayMinor &&
        projection == other.projection &&
        envelopes == other.envelopes;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, period.hashCode);
    _$hash = $jc(_$hash, currency.hashCode);
    _$hash = $jc(_$hash, freeFundsTotalMinor.hashCode);
    _$hash = $jc(_$hash, safeToSpendPerDayMinor.hashCode);
    _$hash = $jc(_$hash, projection.hashCode);
    _$hash = $jc(_$hash, envelopes.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'CurrentBudget')
          ..add('period', period)
          ..add('currency', currency)
          ..add('freeFundsTotalMinor', freeFundsTotalMinor)
          ..add('safeToSpendPerDayMinor', safeToSpendPerDayMinor)
          ..add('projection', projection)
          ..add('envelopes', envelopes))
        .toString();
  }
}

class CurrentBudgetBuilder
    implements Builder<CurrentBudget, CurrentBudgetBuilder> {
  _$CurrentBudget? _$v;

  IncomePeriodBuilder? _period;
  IncomePeriodBuilder get period => _$this._period ??= IncomePeriodBuilder();
  set period(IncomePeriodBuilder? period) => _$this._period = period;

  Currency? _currency;
  Currency? get currency => _$this._currency;
  set currency(Currency? currency) => _$this._currency = currency;

  int? _freeFundsTotalMinor;
  int? get freeFundsTotalMinor => _$this._freeFundsTotalMinor;
  set freeFundsTotalMinor(int? freeFundsTotalMinor) =>
      _$this._freeFundsTotalMinor = freeFundsTotalMinor;

  int? _safeToSpendPerDayMinor;
  int? get safeToSpendPerDayMinor => _$this._safeToSpendPerDayMinor;
  set safeToSpendPerDayMinor(int? safeToSpendPerDayMinor) =>
      _$this._safeToSpendPerDayMinor = safeToSpendPerDayMinor;

  BudgetProjectionBuilder? _projection;
  BudgetProjectionBuilder get projection =>
      _$this._projection ??= BudgetProjectionBuilder();
  set projection(BudgetProjectionBuilder? projection) =>
      _$this._projection = projection;

  ListBuilder<BudgetEnvelope>? _envelopes;
  ListBuilder<BudgetEnvelope> get envelopes =>
      _$this._envelopes ??= ListBuilder<BudgetEnvelope>();
  set envelopes(ListBuilder<BudgetEnvelope>? envelopes) =>
      _$this._envelopes = envelopes;

  CurrentBudgetBuilder() {
    CurrentBudget._defaults(this);
  }

  CurrentBudgetBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _period = $v.period.toBuilder();
      _currency = $v.currency;
      _freeFundsTotalMinor = $v.freeFundsTotalMinor;
      _safeToSpendPerDayMinor = $v.safeToSpendPerDayMinor;
      _projection = $v.projection.toBuilder();
      _envelopes = $v.envelopes.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(CurrentBudget other) {
    _$v = other as _$CurrentBudget;
  }

  @override
  void update(void Function(CurrentBudgetBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  CurrentBudget build() => _build();

  _$CurrentBudget _build() {
    _$CurrentBudget _$result;
    try {
      _$result = _$v ??
          _$CurrentBudget._(
            period: period.build(),
            currency: BuiltValueNullFieldError.checkNotNull(
                currency, r'CurrentBudget', 'currency'),
            freeFundsTotalMinor: BuiltValueNullFieldError.checkNotNull(
                freeFundsTotalMinor, r'CurrentBudget', 'freeFundsTotalMinor'),
            safeToSpendPerDayMinor: BuiltValueNullFieldError.checkNotNull(
                safeToSpendPerDayMinor,
                r'CurrentBudget',
                'safeToSpendPerDayMinor'),
            projection: projection.build(),
            envelopes: envelopes.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'period';
        period.build();

        _$failedField = 'projection';
        projection.build();
        _$failedField = 'envelopes';
        envelopes.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'CurrentBudget', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
