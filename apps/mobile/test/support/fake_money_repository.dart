import 'dart:async';

import 'package:simpul/features/allocate/domain/allocation.dart';
import 'package:simpul/features/money/data/money_repository.dart';
import 'package:simpul/features/money_view/activity_record.dart';
import 'package:simpul/features/money_view/money_view.dart';
import 'package:simpul/features/streak/domain/streak.dart';
import 'package:simpul/features/overview/domain/daily_spending.dart';
import 'package:simpul/features/report/domain/category_report.dart';
import 'package:simpul/features/report/domain/month_report.dart';
import 'package:simpul/features/report/domain/month_trend.dart';
import 'package:simpul/features/report/domain/ratio_report.dart';
import 'package:simpul_api/simpul_api.dart'
    show JournalDetail, JournalList, JournalListItem, standardSerializers;

import 'money_fixtures.dart';

/// One journal call as the screen sent it.
typedef JournalCall = ({
  String method,
  Map<String, Object?> args,
  String key,
  DateTime at,
});

/// Answers [load] with [view], or throws [error]; [gate] holds the answer.
/// Journal calls are kept in [calls]; they throw [journalError] when set,
/// wait for [journalGate], and report [overspent].
class FakeMoneyRepository implements MoneyRepository {
  FakeMoneyRepository([this.view = MoneyView.empty]);

  MoneyView view;
  Object? error;
  Completer<void>? gate;
  var loads = 0;

  final calls = <JournalCall>[];
  Object? journalError;
  Completer<void>? journalGate;
  var overspent = false;
  var fxDeviation = false;

  /// What [categories] answers, or throws.
  List<JournalCategory> catalog = const [];
  Object? catalogError;
  var catalogReads = 0;

  /// What [lastAllocation] and [shortfalls] answer.
  List<BudgetShare> last = const [];
  List<Shortfall> suggestions = const [];

  @override
  Future<JournalOutcome> updateBudget(
    String id, {
    String? name,
    int? limitMinor,
    int? targetMinor,
    String? kind,
    String? period,
    DateTime? targetDate,
    List<GoalPart>? parts,
    String? icon,
    String? categoryId,
  }) => _record('updateBudget', '', DateTime.now(), {
    'id': id,
    'name': name,
    'limitMinor': limitMinor,
    'targetMinor': targetMinor,
    'kind': kind,
    'period': period,
    'targetDate': targetDate,
    'icon': ?icon,
    'categoryId': ?categoryId,
    'parts': ?parts,
  });

  @override
  Future<JournalOutcome> archiveBudget(String id) =>
      _record('archiveBudget', '', DateTime.now(), {'id': id});

  @override
  Future<JournalOutcome> createWallet({
    required String name,
    required String type,
    required String institutionCode,
    required String institutionName,
    required String currency,
    required bool budgeted,
    required int openingMinor,
    String? design,
    required String idempotencyKey,
  }) => _record('createWallet', idempotencyKey, DateTime.now(), {
    'name': name,
    'type': type,
    'institutionCode': institutionCode,
    'currency': currency,
    'budgeted': budgeted,
    'openingMinor': openingMinor,
    'design': ?design,
  });

  @override
  Future<JournalOutcome> createPocket({
    required String walletId,
    required String name,
    required String idempotencyKey,
  }) => _record('createPocket', idempotencyKey, DateTime.now(), {
    'walletId': walletId,
    'name': name,
  });

  @override
  Future<JournalOutcome> renameAccount(String id, String name) =>
      _record('renameAccount', '', DateTime.now(), {'id': id, 'name': name});

  @override
  Future<JournalOutcome> setCardDesign(
    String id, {
    required String design,
    String? color,
  }) => _record('setCardDesign', '', DateTime.now(), {
    'id': id,
    'design': design,
    'color': color,
  });

  @override
  Future<JournalOutcome> adjustAccount({
    required String accountId,
    required int balanceMinor,
    required String idempotencyKey,
  }) => _record('adjustAccount', idempotencyKey, DateTime.now(), {
    'accountId': accountId,
    'balanceMinor': balanceMinor,
  });

  @override
  Future<JournalOutcome> archiveAccount(String id) =>
      _record('archiveAccount', '', DateTime.now(), {'id': id});

  /// What [journal] answers by id; it throws [detailError] when set.
  final journals = <String, JournalDetail>{};
  Object? detailError;
  final updates = <({String id, String note, String? categoryId})>[];

  @override
  Future<JournalDetail> journal(String id) async {
    if (detailError case final e?) throw e;
    return journals[id]!;
  }

  @override
  Future<JournalOutcome> reverse(String id, {required String idempotencyKey}) =>
      _record('reverse', idempotencyKey, DateTime.now(), {'id': id});

  @override
  Future<JournalOutcome> amendJournal({
    required String id,
    String? accountId,
    String? budgetId,
    String? fromAccountId,
    String? fromBudgetId,
    String? toAccountId,
    String? toBudgetId,
    required int amountMinor,
    required DateTime occurredAt,
    String? note,
    String? categoryId,
    required String idempotencyKey,
  }) => _record('amend', idempotencyKey, occurredAt, {
    'id': id,
    'accountId': accountId,
    'budgetId': budgetId,
    'fromAccountId': fromAccountId,
    'fromBudgetId': fromBudgetId,
    'toAccountId': toAccountId,
    'toBudgetId': toBudgetId,
    'amountMinor': amountMinor,
    'note': note,
    'categoryId': ?categoryId,
  });

  @override
  Future<JournalDetail> updateJournal(
    String id, {
    required String note,
    String? categoryId,
  }) async {
    if (journalError case final e?) throw e;
    updates.add((id: id, note: note, categoryId: categoryId));
    return journals[id] = journals[id]!.rebuild(
      (b) => b
        ..note = note
        ..categoryId = categoryId ?? b.categoryId,
    );
  }

  /// What [monthReport] answers by (year, month); a month without one is
  /// empty. It throws [reportError] when set.
  Map<(int, int), MonthReport> reports = {};
  Object? reportError;
  final reportAsked = <(int, int)>[];

  @override
  Future<MonthReport> monthReport(int year, int month) async {
    reportAsked.add((year, month));
    if (reportError case final e?) throw e;
    return reports[(year, month)] ??
        const MonthReport(currency: 'IDR', inflowMinor: 0, outflowMinor: 0);
  }

  /// What [flow] answers. It throws [flowError] when set.
  MonthReport span = const MonthReport(
    currency: 'IDR',
    inflowMinor: 0,
    outflowMinor: 0,
  );
  Object? flowError;
  final flowAsked = <(DateTime, DateTime)>[];

  @override
  Future<MonthReport> flow(
    DateTime from,
    DateTime to, {
    String? accountId,
  }) async {
    if (accountId != null) accountFlowAsked.add(accountId);
    flowAsked.add((from, to));
    if (flowError case final e?) throw e;
    // A whole month answers as [monthReport] does.
    return reports[(from.year, from.month)] ?? span;
  }

  final accountFlowAsked = <String>[];

  /// What [categoryReport] answers for one account, by its id.
  Map<String, CategoryReport> accountSpending = {};

  /// What [categoryReport] answers. It throws [categoryError] when set.
  CategoryReport categorySpending = const CategoryReport(
    currency: 'IDR',
    items: [],
  );
  CategoryReport categoryIncome = const CategoryReport(
    currency: 'IDR',
    items: [],
  );
  Object? categoryError;

  @override
  Future<CategoryReport> categoryReport(
    DateTime from,
    DateTime to, {
    String? accountId,
    bool income = false,
  }) async {
    categoriesAsked.add((from, to));
    if (categoryError case final e?) throw e;
    if (income) return categoryIncome;
    return accountSpending[accountId] ?? categorySpending;
  }

  /// What [dailySpending] answers. It throws [dailyError] when set.
  DailySpending daily = const DailySpending(
    currency: 'IDR',
    days: [],
    before: [],
  );
  Object? dailyError;

  /// Holds the daily spending back, as a slow network would.
  Completer<void>? dailyGate;

  @override
  Future<DailySpending> dailySpending(int year, int month) async {
    await dailyGate?.future;
    if (dailyError case final e?) throw e;
    return daily;
  }

  /// What [streak] answers, counted from these days. It throws [streakError]
  /// when set.
  List<DateTime> recorded = const [];
  Object? streakError;

  /// Holds a streak back, as a slow network would.
  Completer<void>? streakGate;

  @override
  Future<Streak> streak(int year, int month) async {
    await streakGate?.future;
    if (streakError case final e?) throw e;
    final now = DateTime.now();
    return Streak.of(recorded, DateTime(now.year, now.month, now.day));
  }

  /// What [monthTrend] answers; empty when unset. It throws [trendError]
  /// when set.
  MonthTrend? trend;
  Object? trendError;
  final trendAsked = <(int, int)>[];

  @override
  Future<MonthTrend> monthTrend(int year, int month) async {
    trendAsked.add((year, month));
    if (trendError case final e?) throw e;
    return trend ?? const MonthTrend(currency: 'IDR', months: []);
  }

  /// What [ratioReport] answers; empty when unset. It throws [ratioError]
  /// when set.
  RatioReport? ratio;
  Object? ratioError;
  var ratioAsked = 0;

  @override
  Future<RatioReport> ratioReport() async {
    ratioAsked++;
    if (ratioError case final e?) throw e;
    return ratio ??
        const RatioReport(currency: 'IDR', kinds: [], unassignedMinor: 0);
  }

  /// What [accountHistory] answers per cursor ('' is the first page); it
  /// throws [historyError] when set.
  Map<String, HistoryPage> history = {};
  Object? historyError;

  /// Failures of single pages, by cursor.
  final pageErrors = <String, Object>{};

  /// Holds the answer of [accountHistory] while set.
  Completer<void>? historyGate;
  final historyAsked = <(String?, String?)>[];
  final limitsAsked = <int?>[];

  /// Holds single pages, by cursor.
  final pageGates = <String, Completer<void>>{};

  /// (type, search) of every ask for journals.
  final filtersAsked = <(String?, String?)>[];
  final earnedOnAsked = <String>[];

  /// The journals of the days picked on Home, and which days were asked.
  List<JournalListItem> spanJournals = [];
  final spanAsked = <(DateTime, DateTime)>[];

  /// The days a category report was asked for.
  final categoriesAsked = <(DateTime, DateTime)>[];
  Object? spanError;

  /// The category codes sent with a search.
  final searchCategoriesAsked = <String>[];

  /// The account and categories asked for with `spentOn`.
  final spentOnAsked = <(String?, String)>[];

  @override
  Future<HistoryPage> accountHistory(
    String? accountId, {
    String? cursor,
    DateTime? from,
    DateTime? to,
    int? limit,
    List<String>? spentOn,
    List<String>? earnedOn,
    String? type,
    String? search,
    List<String>? searchCategories,
  }) async {
    historyAsked.add((accountId, cursor));
    limitsAsked.add(limit);
    filtersAsked.add((type, search));
    if (searchCategories != null) {
      searchCategoriesAsked.add(searchCategories.join(','));
    }
    if (earnedOn != null) earnedOnAsked.add(earnedOn.join(','));
    if (spentOn != null) spentOnAsked.add((accountId, spentOn.join(',')));
    if (from != null && to != null) {
      spanAsked.add((from, to));
      if (spanError case final e?) throw e;
      return (items: spanJournals, nextCursor: null);
    }
    final page = history[cursor ?? ''];
    await historyGate?.future;
    await pageGates[cursor]?.future;
    if (historyError ?? pageErrors[cursor] case final e?) throw e;
    if (page != null) return page;
    return (
      items: history.isEmpty
          ? _ofView(accountId, type)
          : const <JournalListItem>[],
      nextCursor: null,
    );
  }

  /// The activity of [view] as the server's history lists it, newest first.
  List<JournalListItem> _ofView(String? accountId, String? type) {
    final free = view.freeFundsId ?? 'ff';
    final items = <Map<String, Object?>>[];
    for (final (i, r) in view.activity.indexed.toList().reversed) {
      final name = switch (r.kind) {
        ActivityKind.income => 'INCOME',
        ActivityKind.expense => 'EXPENSE',
        ActivityKind.transferBudgets => 'ENVELOPE_TRANSFER',
        ActivityKind.transferAccounts => 'ACCOUNT_TRANSFER',
        ActivityKind.transferCurrencies => 'FX_TRANSFER',
        ActivityKind.allocation => 'ALLOCATION',
        ActivityKind.adjustment => 'ADJUSTMENT',
        ActivityKind.openingBalance => 'OPENING_BALANCE',
        ActivityKind.assetSale => 'ASSET_SALE',
        ActivityKind.reversal => 'REVERSAL',
      };
      if (type != null && type != name) continue;
      final sides = [r.from, r.to].nonNulls;
      if (accountId != null &&
          !sides.any((s) => s.place.walletId == accountId)) {
        continue;
      }
      Map<String, Object?> posting(ActivitySide s, int minor, String money) =>
          postingJson(
            s.place.pocket ?? s.place.walletId,
            s.budgeted ? s.place.budget ?? free : null,
            minor,
            money,
          );
      items.add({
        ...journalItemJson(r.journalId ?? 'v$i', name, [
          if (r.from case final s?) posting(s, -r.amountMinor, r.currency),
          if (r.to case final s?)
            posting(
              s,
              r.amountInMinor ?? r.amountMinor,
              r.currencyIn ?? r.currency,
            ),
        ], note: r.note),
        'occurredAt': r.occurredAt.toUtc().toIso8601String(),
        if (r.voided) 'reversedAt': r.occurredAt.toUtc().toIso8601String(),
        if (r.originalAmountMinor case final was?) ...{
          'originalAmountMinor': was,
          'originalCurrency': r.currency,
        },
      });
    }
    return standardSerializers
        .deserializeWith(JournalList.serializer, journalListJson(items))!
        .items
        .toList();
  }

  @override
  Future<List<JournalCategory>> categories() async {
    catalogReads++;
    if (catalogError case final e?) throw e;
    return catalog;
  }

  @override
  Future<MoneyView> load() async {
    loads++;
    await gate?.future;
    if (error case final e?) throw e;
    return view;
  }

  Future<JournalOutcome> _record(
    String method,
    String key,
    DateTime at,
    Map<String, Object?> args,
  ) async {
    calls.add((method: method, args: args, key: key, at: at));
    await journalGate?.future;
    if (journalError case final e?) throw e;
    return JournalOutcome(
      overspent: overspent,
      fxDeviation: fxDeviation,
      journalId: 'j-${calls.length}',
    );
  }

  @override
  Future<JournalOutcome> allocate({
    required String accountId,
    required List<BudgetShare> lines,
    required String idempotencyKey,
    required DateTime occurredAt,
  }) => _record('allocate', idempotencyKey, occurredAt, {
    'accountId': accountId,
    'lines': lines,
  });

  final createdBudgets = <Map<String, Object?>>[];

  @override
  Future<void> createBudget({
    required String name,
    required String kind,
    required String period,
    int? limitMinor,
    String? icon,
    String? categoryId,
  }) async {
    createdBudgets.add({
      'name': name,
      'kind': kind,
      'period': period,
      'limitMinor': limitMinor,
      'icon': ?icon,
      'categoryId': ?categoryId,
    });
    if (createError case final e?) throw e;
  }

  /// What [createTarget] answers; it throws [createError] when set.
  var createdId = 'e-new';
  Object? createError;
  final created = <Map<String, Object?>>[];

  @override
  Future<String> createTarget({
    required String name,
    required int targetMinor,
    required DateTime targetDate,
    List<GoalPart> parts = const [],
  }) async {
    created.add({
      'name': name,
      'targetMinor': targetMinor,
      'targetDate': targetDate,
      'parts': parts,
    });
    if (createError case final e?) throw e;
    return createdId;
  }

  @override
  Future<List<BudgetShare>> lastAllocation(String accountId) async => last;

  @override
  Future<List<Shortfall>> shortfalls(String accountId) async => suggestions;

  @override
  Future<JournalOutcome> income({
    required String accountId,
    required int amountMinor,
    required String idempotencyKey,
    required DateTime occurredAt,
    String? note,
    String? categoryId,
  }) => _record('income', idempotencyKey, occurredAt, {
    'accountId': accountId,
    'amountMinor': amountMinor,
    'note': note,
    'categoryId': ?categoryId,
  });

  @override
  Future<JournalOutcome> expense({
    required String accountId,
    String? budgetId,
    required int amountMinor,
    required String idempotencyKey,
    required DateTime occurredAt,
    String? note,
    String? categoryId,
  }) => _record('expense', idempotencyKey, occurredAt, {
    'accountId': accountId,
    'budgetId': budgetId,
    'amountMinor': amountMinor,
    'note': note,
    'categoryId': ?categoryId,
  });

  @override
  Future<JournalOutcome> transferBudgets({
    required String accountId,
    required String fromBudgetId,
    required String toBudgetId,
    required int amountMinor,
    required String idempotencyKey,
    required DateTime occurredAt,
    String? note,
  }) => _record('transferBudgets', idempotencyKey, occurredAt, {
    'accountId': accountId,
    'fromBudgetId': fromBudgetId,
    'toBudgetId': toBudgetId,
    'amountMinor': amountMinor,
    'note': note,
  });

  @override
  Future<JournalOutcome> transferAccounts({
    required String fromAccountId,
    String? fromBudgetId,
    required String toAccountId,
    String? toBudgetId,
    required int amountMinor,
    required String idempotencyKey,
    required DateTime occurredAt,
    String? note,
  }) => _record('transferAccounts', idempotencyKey, occurredAt, {
    'fromAccountId': fromAccountId,
    'fromBudgetId': fromBudgetId,
    'toAccountId': toAccountId,
    'toBudgetId': toBudgetId,
    'amountMinor': amountMinor,
    'note': note,
  });

  @override
  Future<JournalOutcome> transferFx({
    required String fromAccountId,
    String? fromBudgetId,
    required String toAccountId,
    String? toBudgetId,
    required int amountOutMinor,
    required int amountInMinor,
    required String idempotencyKey,
    required DateTime occurredAt,
    String? note,
  }) => _record('transferFx', idempotencyKey, occurredAt, {
    'fromAccountId': fromAccountId,
    'fromBudgetId': fromBudgetId,
    'toAccountId': toAccountId,
    'toBudgetId': toBudgetId,
    'amountOutMinor': amountOutMinor,
    'amountInMinor': amountInMinor,
    'note': note,
  });
}
