// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'wealth_summary.dart';

// **************************************************************************
// BuiltValueGenerator
// **************************************************************************

class _$WealthSummary extends WealthSummary {
  @override
  final Currency displayCurrency;
  @override
  final Money accountsTotal;
  @override
  final Money totalInvestments;
  @override
  final Money debts;
  @override
  final Money netWorth;
  @override
  final BuiltList<WealthAllocation> allocation;
  @override
  final WealthPnl? unrealizedPnl;
  @override
  final BuiltList<WealthAsset> assets;
  @override
  final WealthFx? fx;

  factory _$WealthSummary([void Function(WealthSummaryBuilder)? updates]) =>
      (WealthSummaryBuilder()..update(updates))._build();

  _$WealthSummary._(
      {required this.displayCurrency,
      required this.accountsTotal,
      required this.totalInvestments,
      required this.debts,
      required this.netWorth,
      required this.allocation,
      this.unrealizedPnl,
      required this.assets,
      this.fx})
      : super._();
  @override
  WealthSummary rebuild(void Function(WealthSummaryBuilder) updates) =>
      (toBuilder()..update(updates)).build();

  @override
  WealthSummaryBuilder toBuilder() => WealthSummaryBuilder()..replace(this);

  @override
  bool operator ==(Object other) {
    if (identical(other, this)) return true;
    return other is WealthSummary &&
        displayCurrency == other.displayCurrency &&
        accountsTotal == other.accountsTotal &&
        totalInvestments == other.totalInvestments &&
        debts == other.debts &&
        netWorth == other.netWorth &&
        allocation == other.allocation &&
        unrealizedPnl == other.unrealizedPnl &&
        assets == other.assets &&
        fx == other.fx;
  }

  @override
  int get hashCode {
    var _$hash = 0;
    _$hash = $jc(_$hash, displayCurrency.hashCode);
    _$hash = $jc(_$hash, accountsTotal.hashCode);
    _$hash = $jc(_$hash, totalInvestments.hashCode);
    _$hash = $jc(_$hash, debts.hashCode);
    _$hash = $jc(_$hash, netWorth.hashCode);
    _$hash = $jc(_$hash, allocation.hashCode);
    _$hash = $jc(_$hash, unrealizedPnl.hashCode);
    _$hash = $jc(_$hash, assets.hashCode);
    _$hash = $jc(_$hash, fx.hashCode);
    _$hash = $jf(_$hash);
    return _$hash;
  }

  @override
  String toString() {
    return (newBuiltValueToStringHelper(r'WealthSummary')
          ..add('displayCurrency', displayCurrency)
          ..add('accountsTotal', accountsTotal)
          ..add('totalInvestments', totalInvestments)
          ..add('debts', debts)
          ..add('netWorth', netWorth)
          ..add('allocation', allocation)
          ..add('unrealizedPnl', unrealizedPnl)
          ..add('assets', assets)
          ..add('fx', fx))
        .toString();
  }
}

class WealthSummaryBuilder
    implements Builder<WealthSummary, WealthSummaryBuilder> {
  _$WealthSummary? _$v;

  Currency? _displayCurrency;
  Currency? get displayCurrency => _$this._displayCurrency;
  set displayCurrency(Currency? displayCurrency) =>
      _$this._displayCurrency = displayCurrency;

  MoneyBuilder? _accountsTotal;
  MoneyBuilder get accountsTotal => _$this._accountsTotal ??= MoneyBuilder();
  set accountsTotal(MoneyBuilder? accountsTotal) =>
      _$this._accountsTotal = accountsTotal;

  MoneyBuilder? _totalInvestments;
  MoneyBuilder get totalInvestments =>
      _$this._totalInvestments ??= MoneyBuilder();
  set totalInvestments(MoneyBuilder? totalInvestments) =>
      _$this._totalInvestments = totalInvestments;

  MoneyBuilder? _debts;
  MoneyBuilder get debts => _$this._debts ??= MoneyBuilder();
  set debts(MoneyBuilder? debts) => _$this._debts = debts;

  MoneyBuilder? _netWorth;
  MoneyBuilder get netWorth => _$this._netWorth ??= MoneyBuilder();
  set netWorth(MoneyBuilder? netWorth) => _$this._netWorth = netWorth;

  ListBuilder<WealthAllocation>? _allocation;
  ListBuilder<WealthAllocation> get allocation =>
      _$this._allocation ??= ListBuilder<WealthAllocation>();
  set allocation(ListBuilder<WealthAllocation>? allocation) =>
      _$this._allocation = allocation;

  WealthPnlBuilder? _unrealizedPnl;
  WealthPnlBuilder get unrealizedPnl =>
      _$this._unrealizedPnl ??= WealthPnlBuilder();
  set unrealizedPnl(WealthPnlBuilder? unrealizedPnl) =>
      _$this._unrealizedPnl = unrealizedPnl;

  ListBuilder<WealthAsset>? _assets;
  ListBuilder<WealthAsset> get assets =>
      _$this._assets ??= ListBuilder<WealthAsset>();
  set assets(ListBuilder<WealthAsset>? assets) => _$this._assets = assets;

  WealthFxBuilder? _fx;
  WealthFxBuilder get fx => _$this._fx ??= WealthFxBuilder();
  set fx(WealthFxBuilder? fx) => _$this._fx = fx;

  WealthSummaryBuilder() {
    WealthSummary._defaults(this);
  }

  WealthSummaryBuilder get _$this {
    final $v = _$v;
    if ($v != null) {
      _displayCurrency = $v.displayCurrency;
      _accountsTotal = $v.accountsTotal.toBuilder();
      _totalInvestments = $v.totalInvestments.toBuilder();
      _debts = $v.debts.toBuilder();
      _netWorth = $v.netWorth.toBuilder();
      _allocation = $v.allocation.toBuilder();
      _unrealizedPnl = $v.unrealizedPnl?.toBuilder();
      _assets = $v.assets.toBuilder();
      _fx = $v.fx?.toBuilder();
      _$v = null;
    }
    return this;
  }

  @override
  void replace(WealthSummary other) {
    _$v = other as _$WealthSummary;
  }

  @override
  void update(void Function(WealthSummaryBuilder)? updates) {
    if (updates != null) updates(this);
  }

  @override
  WealthSummary build() => _build();

  _$WealthSummary _build() {
    _$WealthSummary _$result;
    try {
      _$result = _$v ??
          _$WealthSummary._(
            displayCurrency: BuiltValueNullFieldError.checkNotNull(
                displayCurrency, r'WealthSummary', 'displayCurrency'),
            accountsTotal: accountsTotal.build(),
            totalInvestments: totalInvestments.build(),
            debts: debts.build(),
            netWorth: netWorth.build(),
            allocation: allocation.build(),
            unrealizedPnl: _unrealizedPnl?.build(),
            assets: assets.build(),
            fx: _fx?.build(),
          );
    } catch (_) {
      late String _$failedField;
      try {
        _$failedField = 'accountsTotal';
        accountsTotal.build();
        _$failedField = 'totalInvestments';
        totalInvestments.build();
        _$failedField = 'debts';
        debts.build();
        _$failedField = 'netWorth';
        netWorth.build();
        _$failedField = 'allocation';
        allocation.build();
        _$failedField = 'unrealizedPnl';
        _unrealizedPnl?.build();
        _$failedField = 'assets';
        assets.build();
        _$failedField = 'fx';
        _fx?.build();
      } catch (e) {
        throw BuiltValueNestedFieldError(
            r'WealthSummary', _$failedField, e.toString());
      }
      rethrow;
    }
    replace(_$result);
    return _$result;
  }
}

// ignore_for_file: deprecated_member_use_from_same_package,type=lint
