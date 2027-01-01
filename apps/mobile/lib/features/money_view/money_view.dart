/// What Home and Wallet show. Until the ledger exists (TKT-10, 14) it comes
/// from the setup draft, or from sample data for a demo.
library;

import '../fx/domain/fx_math.dart';
import '../fx/domain/sample_fx.dart';
import '../setup/domain/setup_draft.dart';
import '../wealth/domain/asset.dart' show FxStamp;
import 'activity_record.dart';

/// One line of a goal's plan; it holds no money of its own (BR-53).
/// [paid] is covered in full, whatever is saved.
typedef GoalPart = ({String name, int amountMinor, bool paid});

class BudgetView {
  const BudgetView({
    required this.name,
    required this.remainingMinor,
    required this.limitMinor,
    this.unfunded = false,
    this.target = false,
    this.targetDate,
    this.parts = const [],
    this.requiredPerPeriodMinor,
    this.id,
    this.kind,
    this.period,
    this.defaultCategoryId,
    this.icon,
  });

  /// Tells two Budgets of one name apart; the name does when null.
  final String? id;

  final String name;

  /// Negative when the budget is over its limit.
  final int remainingMinor;
  final int limitMinor;

  /// A savings goal: the limit is what to reach, not what may be spent.
  final bool target;

  /// Calendar date a goal is due; null without one.
  final DateTime? targetDate;

  /// The plan of a goal, in the order savings fill it.
  final List<GoalPart> parts;

  /// To set aside each income period to reach the goal (BR-29), from the
  /// server; null without a date.
  final int? requiredPerPeriodMinor;

  /// NEEDS, WANTS or SAVINGS, and NONE, DAILY, WEEKLY or MONTHLY, from the
  /// server; null in the sample.
  final String? kind;
  final String? period;

  /// The EXPENSE category an expense on it takes unless one is chosen; null
  /// without one and in the sample.
  final String? defaultCategoryId;

  /// A key of `budgetIcons`; anything else follows the name.
  final String? icon;

  /// No money was ever put in it: nothing is left, yet none of its limit is
  /// used.
  final bool unfunded;

  String get key => id ?? name;

  BudgetView copyWith({int? remainingMinor, int? limitMinor}) => BudgetView(
    id: id,
    name: name,
    remainingMinor: remainingMinor ?? this.remainingMinor,
    limitMinor: limitMinor ?? this.limitMinor,
    target: target,
    targetDate: targetDate,
    parts: parts,
    requiredPerPeriodMinor: requiredPerPeriodMinor,
    kind: kind,
    period: period,
    defaultCategoryId: defaultCategoryId,
    icon: icon,
  );

  BudgetView add(int delta) => copyWith(remainingMinor: remainingMinor + delta);
}

class PocketView {
  const PocketView({
    this.id,
    required this.name,
    required this.balanceMinor,
    required this.freeFundsMinor,
    this.budgets = const [],
  });

  /// The server's account id; null for the sample.
  final String? id;

  final String name;
  final int balanceMinor;
  final int freeFundsMinor;
  final List<BudgetView> budgets;

  String get key => id ?? name;
}

class WalletView {
  const WalletView({
    required this.id,
    required this.institutionCode,
    required this.institutionName,
    required this.name,
    required this.currency,
    required this.budgeted,
    required this.balanceMinor,
    required this.freeFundsMinor,
    this.pockets = const [],
    this.budgets = const [],
    this.digits,
    this.design,
    this.color,
  });

  final String id;
  final String institutionCode;
  final String institutionName;
  final String name;
  final String currency;
  final bool budgeted;
  final int balanceMinor;
  final int freeFundsMinor;
  final List<PocketView> pockets;

  /// Budgets of a Wallet without Pockets.
  final List<BudgetView> budgets;

  /// Last digits of the card, when known.
  final String? digits;

  /// The card design picked (ADR-0029); null is the institution's default.
  final String? design;

  /// "#RRGGBB" of the plain card, when the user picked one.
  final String? color;

  WalletView copyWith({
    required int balanceMinor,
    required int freeFundsMinor,
    required List<PocketView> pockets,
    required List<BudgetView> budgets,
  }) => WalletView(
    id: id,
    institutionCode: institutionCode,
    institutionName: institutionName,
    name: name,
    currency: currency,
    budgeted: budgeted,
    balanceMinor: balanceMinor,
    freeFundsMinor: freeFundsMinor,
    pockets: pockets,
    budgets: budgets,
    digits: digits,
    design: design,
    color: color,
  );
}

class TransactionView {
  const TransactionView({
    required this.title,
    required this.detail,
    required this.amountMinor,
    this.daysAgo = 0,
    this.currency = 'IDR',
    this.transfer = false,
    this.budget,
    this.balanceMinor,
    this.journalId,
    this.counts = true,
  });

  /// Whether a day total adds it up: live income and spending only.
  final bool counts;

  /// The balance of the account after it, in an account's history only.
  final int? balanceMinor;

  /// The server's journal behind the row; null for a move only in memory.
  final String? journalId;

  TransactionView withBalance(int? balance) => TransactionView(
    title: title,
    detail: detail,
    amountMinor: amountMinor,
    daysAgo: daysAgo,
    currency: currency,
    transfer: transfer,
    budget: budget,
    balanceMinor: balance,
    journalId: journalId,
    counts: counts,
  );

  /// The key of the Budget it came out of or went into.
  final String? budget;

  final String title;
  final String detail;

  /// Signed: spending is negative. A transfer is positive.
  final int amountMinor;
  final int daysAgo;
  final String currency;
  final bool transfer;
}

class MoneyView {
  const MoneyView({
    required this.currency,
    required this.wallets,
    required this.budgets,
    required this.freeFundsMinor,
    this.freeFundsId,
    this.spentMinor = 0,
    this.budgetSpent = const {},
    this.incomeMinor = 0,
    this.plannedIncomeMinor = 0,
    this.safePerDayMinor,
    this.fx,
    this.convertedTotalMinor,
    this.foreignExcludedCount = 0,
    this.approximated = false,
    this.periodStart,
    this.periodEnd,
    this.transactions = const [],
    this.activity = const [],
    this.activityCursor,
    this.sample = false,
  });

  /// A user with nothing on the server yet, or whose first load failed.
  static const empty = MoneyView(
    currency: 'IDR',
    wallets: [],
    budgets: [],
    freeFundsMinor: 0,
  );

  /// Base currency; totals only add Wallets in it (conversion is TKT-19).
  final String currency;
  final List<WalletView> wallets;
  final List<BudgetView> budgets;
  final int freeFundsMinor;

  /// The server's Dana Bebas envelope; a Budget transfer names it (null in
  /// the sample and a draft).
  final String? freeFundsId;
  final int spentMinor;

  /// Spent on each Budget in its window, by id, from the server (BR-24): not
  /// the limit less what is left, once money moved in from elsewhere.
  final Map<String, int> budgetSpent;
  final int incomeMinor;
  final int plannedIncomeMinor;

  /// From the server (BR-46); null hides the line.
  final int? safePerDayMinor;

  /// The rate behind the converted total; null when nothing was converted.
  final FxStamp? fx;

  /// The server's total of every Wallet in [currency] (FR-ACC-02).
  final int? convertedTotalMinor;

  /// Foreign-currency journals the period figures leave out (BR-35), and
  /// whether they used the nearest rate instead of the day's.
  final int foreignExcludedCount;
  final bool approximated;

  /// The income period behind [spentMinor] and [incomeMinor], both days
  /// included; null in the sample and a draft.
  final DateTime? periodStart;
  final DateTime? periodEnd;
  final List<TransactionView> transactions;

  /// The server's newest journals, oldest first; the sample and a draft keep
  /// their rows in [transactions].
  final List<ActivityRecord> activity;

  /// Where the journals older than [activity] start; null when it holds all.
  final String? activityCursor;
  final bool sample;

  /// Every Wallet in [currency]: the server's grand total, else each Wallet
  /// converted at [fx] and rounded on its own (BR-32). A Wallet in another
  /// currency with no rate at all is left out, see [totalLeavesOutForeign].
  int get totalMinor =>
      convertedTotalMinor ??
      wallets.fold(0, (sum, w) {
        if (w.currency == currency) return sum + w.balanceMinor;
        final rate = fx?.rate;
        if (rate == null) return sum;
        return sum +
            convertMinor(
              w.balanceMinor,
              from: w.currency,
              to: currency,
              rate: rate,
            );
      });

  /// How many Wallets [totalMinor] adds up.
  int get walletsInTotal => totalLeavesOutForeign
      ? wallets.where((w) => w.currency == currency).length
      : wallets.length;

  bool get totalLeavesOutForeign =>
      convertedTotalMinor == null &&
      fx == null &&
      wallets.any((w) => w.currency != currency);

  MoneyView copyWith({
    List<WalletView>? wallets,
    List<BudgetView>? budgets,
    int? freeFundsMinor,
    int? spentMinor,
    Map<String, int>? budgetSpent,
    int? incomeMinor,
    DateTime? periodStart,
    DateTime? periodEnd,
    bool dropSafePerDay = false,
    List<TransactionView>? transactions,
    List<ActivityRecord>? activity,
    String? activityCursor,
  }) => MoneyView(
    currency: currency,
    wallets: wallets ?? this.wallets,
    budgets: budgets ?? this.budgets,
    freeFundsMinor: freeFundsMinor ?? this.freeFundsMinor,
    freeFundsId: freeFundsId,
    spentMinor: spentMinor ?? this.spentMinor,
    budgetSpent: budgetSpent ?? this.budgetSpent,
    incomeMinor: incomeMinor ?? this.incomeMinor,
    plannedIncomeMinor: plannedIncomeMinor,
    safePerDayMinor: dropSafePerDay ? null : safePerDayMinor,
    fx: fx,
    convertedTotalMinor: convertedTotalMinor,
    foreignExcludedCount: foreignExcludedCount,
    approximated: approximated,
    periodStart: periodStart ?? this.periodStart,
    periodEnd: periodEnd ?? this.periodEnd,
    transactions: transactions ?? this.transactions,
    activity: activity ?? this.activity,
    activityCursor: activityCursor ?? this.activityCursor,
    sample: sample,
  );

  factory MoneyView.fromDraft(SetupDraft draft) {
    BudgetView budget(SetupBudget b) => BudgetView(
      id: b.id,
      name: b.name,
      remainingMinor: b.amountMinor,
      limitMinor: b.amountMinor,
      target: b.kind == BudgetKind.saving,
      icon: b.icon,
    );
    final active = draft.activeBudgets;
    List<BudgetView> of(String leafId) => [
      for (final b in active)
        if (b.leafId == leafId) budget(b),
    ];
    final leaves = draft.budgetLeaves;
    int free(String leafId) =>
        leaves.any((l) => l.id == leafId) ? draft.freeFunds(leafId) : 0;

    return MoneyView(
      currency: draft.currency,
      budgets: [for (final b in active) budget(b)],
      freeFundsMinor: leaves.fold(0, (sum, l) => sum + free(l.id)),
      wallets: [
        for (final w in draft.wallets)
          WalletView(
            id: w.id,
            institutionCode: w.institutionCode,
            institutionName: w.institutionName,
            name: w.name,
            currency: w.currency,
            budgeted: draft.isBudgeted(w),
            balanceMinor: w.balanceMinor,
            freeFundsMinor: free(w.id),
            budgets: of(w.id),
            pockets: [
              for (final p in w.pockets)
                PocketView(
                  name: p.name,
                  balanceMinor: p.amountMinor,
                  freeFundsMinor: free(p.id),
                  budgets: of(p.id),
                ),
            ],
          ),
      ],
    );
  }
}

const _makan = BudgetView(
  name: 'Makan',
  remainingMinor: 620000,
  limitMinor: 1800000,
);
const _transport = BudgetView(
  name: 'Transport',
  remainingMinor: 220000,
  limitMinor: 600000,
);
const _hiburan = BudgetView(
  name: 'Hiburan',
  remainingMinor: -85000,
  limitMinor: 400000,
);

/// The data of the mockups (S19, S90, S91), for a demo.
// Final, not const: a goal's date and the rate date are DateTimes.
final sampleMoneyView = MoneyView(
  sample: true,
  fx: sampleFxStamp,
  currency: 'IDR',
  freeFundsMinor: 2450000,
  spentMinor: 5230000,
  incomeMinor: 8500000,
  plannedIncomeMinor: 10000000,
  safePerDayMinor: 118000,
  budgets: [_makan, _transport, _hiburan],
  wallets: [
    WalletView(
      id: 's1',
      institutionCode: 'jago',
      institutionName: 'Jago',
      name: 'Utama',
      currency: 'IDR',
      budgeted: true,
      balanceMinor: 3250000,
      freeFundsMinor: 0,
      digits: '4821',
      pockets: [
        PocketView(
          name: 'Harian',
          balanceMinor: 1250000,
          freeFundsMinor: 410000,
          budgets: [_makan, _transport],
        ),
        PocketView(
          name: 'Tabungan',
          balanceMinor: 2000000,
          freeFundsMinor: 0,
          budgets: [
            BudgetView(
              name: 'Dana Darurat',
              remainingMinor: 600000,
              limitMinor: 6000000,
              target: true,
              targetDate: DateTime(2027, 12, 31),
              requiredPerPeriodMinor: 450000,
            ),
            BudgetView(
              name: 'Liburan Bali',
              remainingMinor: 1400000,
              limitMinor: 8000000,
              target: true,
              targetDate: DateTime(2027, 4, 30),
              requiredPerPeriodMinor: 1100000,
            ),
          ],
        ),
      ],
    ),
    WalletView(
      id: 's2',
      institutionCode: 'bca',
      institutionName: 'BCA',
      name: 'Gaji',
      currency: 'IDR',
      budgeted: true,
      balanceMinor: 2350000,
      freeFundsMinor: 2040000,
      budgets: [
        _hiburan,
        BudgetView(
          name: 'Internet',
          remainingMinor: 395000,
          limitMinor: 395000,
        ),
      ],
      digits: '7730',
    ),
    WalletView(
      id: 's3',
      institutionCode: 'gopay',
      institutionName: 'GoPay',
      name: 'Harian',
      currency: 'IDR',
      budgeted: true,
      balanceMinor: 0,
      freeFundsMinor: 0,
      digits: '0912',
    ),
    WalletView(
      id: 's4',
      institutionCode: 'wise',
      institutionName: 'Wise',
      name: 'Dolar',
      currency: 'USD',
      budgeted: false,
      balanceMinor: 25000,
      freeFundsMinor: 0,
      digits: '3305',
    ),
  ],
  transactions: [
    TransactionView(
      title: 'Kopi',
      detail: 'GoPay · Makan',
      amountMinor: -25000,
      budget: 'Makan',
    ),
    TransactionView(
      title: 'Gaji',
      detail: 'BCA · Dana Bebas',
      amountMinor: 7500000,
    ),
    TransactionView(
      title: 'Makan siang',
      detail: 'Jago · Makan',
      amountMinor: -48000,
      budget: 'Makan',
      daysAgo: 1,
    ),
  ],
);
