import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:simpul_api/simpul_api.dart' hide GoalPart;
import 'package:simpul_api/simpul_api.dart' as api show GoalPart;

import '../../../core/api_client.dart';
import '../../allocate/domain/allocation.dart';
import '../../money_view/money_view.dart';
import '../../overview/domain/daily_spending.dart';
import '../../report/domain/category_report.dart';
import '../../report/domain/month_report.dart';
import '../../report/domain/month_trend.dart';
import '../../streak/domain/streak.dart';
import '../../report/domain/ratio_report.dart';
import 'money_mapper.dart';

/// What a recorded journal answers with.
class JournalOutcome {
  const JournalOutcome({
    required this.overspent,
    this.fxDeviation = false,
    this.journalId,
  });

  /// The journal recorded; null when the call recorded none.
  final String? journalId;

  /// The source cell ended below zero; allowed (BR-03), shown as a warning.
  final bool overspent;

  /// The implied rate of an FX transfer is more than 5% off the reference
  /// rate (BR-33); the journal is recorded all the same.
  final bool fxDeviation;
}

/// One page of an account's history, newest first; [nextCursor] is null on
/// the last page. Each item carries the balance after it.
typedef HistoryPage = ({List<JournalListItem> items, String? nextCursor});

/// A system category (BR-10); [code] is what the name is localized by.
typedef JournalCategory = ({String id, String code, bool income});

/// The money screens depend on this only. Failures are the generated
/// client's `DioException`; read them with `problemCode` and `fieldErrors`.
/// [occurredAt] is part of the body the server hashes with the
/// `Idempotency-Key`: a retry must send the same instant to replay.
abstract interface class MoneyRepository {
  Future<MoneyView> load();

  /// The system categories, EXPENSE first, in display order.
  Future<List<JournalCategory>> categories();

  Future<JournalDetail> journal(String id);

  /// Changes one thing of a Budget, on the version just read. A [limitMinor]
  /// keeps the Budget's period (monthly when it had none); zero removes the
  /// limit. [targetMinor] and [targetDate] are for a savings Budget. [kind] is
  /// NEEDS, WANTS or SAVINGS (not SAVINGS drops the target); [period] is NONE
  /// (drops the limit), DAILY, WEEKLY or MONTHLY and needs a limit to exist or
  /// [limitMinor].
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
  });

  /// A Budget must hold nothing in any account.
  Future<JournalOutcome> archiveBudget(String id);

  /// A Wallet. [type] is BANK, EWALLET or CASH; an [openingMinor] above zero
  /// posts an opening balance. [design] is the look of its card.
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
  });

  /// A Pocket of [walletId]; a Wallet that holds money hands it over.
  Future<JournalOutcome> createPocket({
    required String walletId,
    required String name,
    required String idempotencyKey,
  });

  /// Reads the account's version first, so a stale screen cannot overwrite.
  Future<JournalOutcome> renameAccount(String id, String name);

  /// Sets what a Wallet's card looks like (ADR-0029). An empty [design] is the
  /// institution's default; a null [color] keeps the one it has.
  Future<JournalOutcome> setCardDesign(
    String id, {
    required String design,
    String? color,
  });

  /// Records the difference to [balanceMinor], what the account really holds.
  Future<JournalOutcome> adjustAccount({
    required String accountId,
    required int balanceMinor,
    required String idempotencyKey,
  });

  /// A Wallet archives its Pockets too; it must hold nothing.
  Future<JournalOutcome> archiveAccount(String id);

  /// Voids a journal (BR-06); once per journal.
  Future<JournalOutcome> reverse(String id, {required String idempotencyKey});

  /// Replaces a journal by the corrected one in full. Set only the ids its
  /// type takes: [accountId] (and [budgetId] for an expense) for an income or
  /// expense, [accountId] with [fromBudgetId] and [toBudgetId] for a Budget
  /// transfer, the from/to pairs for a Wallet transfer. A null budget id is
  /// left out, which the server reads as Free Funds; a null [categoryId]
  /// keeps the category.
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
  });

  /// An empty [note] clears it; a null [categoryId] leaves the category.
  Future<JournalDetail> updateJournal(
    String id, {
    required String note,
    String? categoryId,
  });

  /// Inflow and outflow of the calendar month [month] of [year] (1 to 12).
  Future<MonthReport> monthReport(int year, int month);

  /// Inflow and outflow from [from] to [to], both days included.
  Future<MonthReport> flow(DateTime from, DateTime to, {String? accountId});

  /// Spending from [from] to [to] by category (BR-49), both days included, or
  /// [income], of [accountId] and its Pockets when given.
  Future<CategoryReport> categoryReport(
    DateTime from,
    DateTime to, {
    String? accountId,
    bool income = false,
  });

  /// The recorded days of a calendar month and of the weeks at its edges, with
  /// the counts over the whole history (BR-50).
  Future<Streak> streak(int year, int month);

  /// Spending per day of a calendar month, up to today, and of the one before.
  Future<DailySpending> dailySpending(int year, int month);

  /// The six calendar months ending at [month] of [year], oldest first.
  Future<MonthTrend> monthTrend(int year, int month);

  /// Spending of the current income period by Budget kind (BR-39).
  Future<RatioReport> ratioReport();

  /// The history of a Wallet (with its Pockets) or Pocket, from [cursor];
  /// a null [accountId] is every Wallet, without balances. [spentOn] keeps
  /// the spending under those category codes, 'none' for without one (BR-49),
  /// [earnedOn] the income. [search] is text in the note or the
  /// place, or a journal under one of [searchCategories].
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
  });

  /// Moves Free Funds of [accountId] into the Budgets of [lines] (BR-04).
  Future<JournalOutcome> allocate({
    required String accountId,
    required List<BudgetShare> lines,
    required String idempotencyKey,
    required DateTime occurredAt,
  });

  /// The lines of the account's newest allocation; empty when there is none.
  Future<List<BudgetShare>> lastAllocation(String accountId);

  /// What each Budget lacks on the account (FR-TRF-08).
  Future<List<Shortfall>> shortfalls(String accountId);

  /// A null [categoryId] leaves it to the server.
  Future<JournalOutcome> income({
    required String accountId,
    required int amountMinor,
    required String idempotencyKey,
    required DateTime occurredAt,
    String? note,
    String? categoryId,
  });

  /// Creates a spending Budget. A [period] of NONE has no [limitMinor]. No
  /// `Idempotency-Key`: a second one with the same name is the server's 409.
  Future<void> createBudget({
    required String name,
    required String kind,
    required String period,
    int? limitMinor,
    String? icon,
    String? categoryId,
  });

  /// Creates a SAVINGS Budget with a target and its date; returns its id.
  /// The call carries no `Idempotency-Key`: a second one with the same name
  /// is the server's 409.
  Future<String> createTarget({
    required String name,
    required int targetMinor,
    required DateTime targetDate,
    List<GoalPart> parts = const [],
  });

  /// A null [budgetId] takes from Free Funds; a null [categoryId] takes the
  /// Budget's default category (BR-10).
  Future<JournalOutcome> expense({
    required String accountId,
    String? budgetId,
    required int amountMinor,
    required String idempotencyKey,
    required DateTime occurredAt,
    String? note,
    String? categoryId,
  });

  Future<JournalOutcome> transferBudgets({
    required String accountId,
    required String fromBudgetId,
    required String toBudgetId,
    required int amountMinor,
    required String idempotencyKey,
    required DateTime occurredAt,
    String? note,
  });

  /// A null [fromBudgetId] takes from Free Funds; a null [toBudgetId] lands
  /// where the server decides (BR-14).
  Future<JournalOutcome> transferAccounts({
    required String fromAccountId,
    String? fromBudgetId,
    required String toAccountId,
    String? toBudgetId,
    required int amountMinor,
    required String idempotencyKey,
    required DateTime occurredAt,
    String? note,
  });

  /// Between a USD and an IDR account, with what leaves and what arrives
  /// (FR-TRF-03). A null budget takes from or lands in Dana Bebas.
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
  });
}

class ApiMoneyRepository implements MoneyRepository {
  ApiMoneyRepository(this._api);

  // The shared dio sends X-Client on every call, so `xClient` stays unset.
  final SimpulApi _api;

  AccountsApi get _accounts => _api.getAccountsApi();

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
  }) async {
    final envelopes = _api.getEnvelopesApi();
    final current = (await envelopes.getEnvelope(id: id)).data!;
    await envelopes.updateEnvelope(
      id: id,
      envelopeUpdate: EnvelopeUpdate((b) {
        b.version = current.version;
        if (name != null) b.name = name;
        if (icon != null) b.icon = icon;
        if (categoryId != null) b.defaultCategoryId = categoryId;
        if (kind != null) b.kind = EnvelopeKind.valueOf(kind);
        if (period != null) b.budgetPeriod = BudgetPeriod.valueOf(period);
        if (limitMinor != null) {
          if (limitMinor == 0) {
            b.budgetPeriod = BudgetPeriod.NONE;
          } else {
            b.budgetPeriod ??= current.budgetPeriod == BudgetPeriod.NONE
                ? BudgetPeriod.MONTHLY
                : current.budgetPeriod;
            b.budgetLimitMinor = limitMinor;
          }
        }
        if (targetMinor != null) b.targetMinor = targetMinor;
        if (targetDate != null) b.targetDate = targetDate.toDate();
        if (parts != null) b.targetParts.replace(_parts(parts));
      }),
    );
    return const JournalOutcome(overspent: false);
  }

  @override
  Future<JournalOutcome> archiveBudget(String id) async {
    await _api.getEnvelopesApi().archiveEnvelope(id: id);
    return const JournalOutcome(overspent: false);
  }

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
  }) async {
    final made = await _accounts.createAccount(
      idempotencyKey: idempotencyKey,
      accountCreate: AccountCreate(
        (b) => b
          ..name = name
          ..type = AccountType.valueOf(type)
          ..institutionCode = institutionCode
          ..institutionName = institutionName
          ..currency = Currency.valueOf(currency)
          ..isBudgeted = budgeted
          ..openingBalanceMinor = openingMinor > 0 ? openingMinor : null,
      ),
    );
    if (design != null) {
      try {
        await setCardDesign(made.data!.id, design: design);
      } on DioException {
        // The Wallet is there; its look can be picked again on its page.
      }
    }
    return const JournalOutcome(overspent: false);
  }

  @override
  Future<JournalOutcome> createPocket({
    required String walletId,
    required String name,
    required String idempotencyKey,
  }) async {
    await _accounts.createAccount(
      idempotencyKey: idempotencyKey,
      accountCreate: AccountCreate(
        (b) => b
          ..name = name
          ..parentAccountId = walletId,
      ),
    );
    return const JournalOutcome(overspent: false);
  }

  @override
  Future<JournalOutcome> renameAccount(String id, String name) async {
    final account = (await _accounts.getAccount(id: id)).data!;
    await _accounts.updateAccount(
      id: id,
      accountUpdate: AccountUpdate(
        (b) => b
          ..version = account.version
          ..name = name,
      ),
    );
    return const JournalOutcome(overspent: false);
  }

  @override
  Future<JournalOutcome> setCardDesign(
    String id, {
    required String design,
    String? color,
  }) async {
    final account = (await _accounts.getAccount(id: id)).data!;
    await _accounts.updateAccount(
      id: id,
      accountUpdate: AccountUpdate(
        (b) => b
          ..version = account.version
          ..cardDesign = design
          ..color = color,
      ),
    );
    return const JournalOutcome(overspent: false);
  }

  @override
  Future<JournalOutcome> adjustAccount({
    required String accountId,
    required int balanceMinor,
    required String idempotencyKey,
  }) async {
    final r = await _accounts.adjustAccount(
      id: accountId,
      idempotencyKey: idempotencyKey,
      accountAdjust: AccountAdjust((b) => b..balanceMinor = balanceMinor),
    );
    return JournalOutcome(
      overspent: r.data!.warnings.contains(
        TransferResultWarningsEnum.CELL_OVERSPENT,
      ),
    );
  }

  @override
  Future<JournalOutcome> archiveAccount(String id) async {
    await _accounts.archiveAccount(id: id);
    return const JournalOutcome(overspent: false);
  }

  @override
  Future<JournalDetail> journal(String id) async =>
      (await _api.getJournalsApi().getJournal(id: id)).data!;

  @override
  Future<JournalOutcome> reverse(
    String id, {
    required String idempotencyKey,
  }) async {
    final r = await _api.getJournalsApi().reverseJournal(
      id: id,
      idempotencyKey: idempotencyKey,
    );
    return JournalOutcome(
      overspent: r.data!.warnings.contains(
        TransferResultWarningsEnum.CELL_OVERSPENT,
      ),
    );
  }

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
  }) async {
    final r = await _api.getJournalsApi().amendJournal(
      id: id,
      idempotencyKey: idempotencyKey,
      journalAmend: JournalAmend(
        (b) => b
          ..accountId = accountId
          ..envelopeId = budgetId
          ..fromAccountId = fromAccountId
          ..fromEnvelopeId = fromBudgetId
          ..toAccountId = toAccountId
          ..toEnvelopeId = toBudgetId
          ..amountMinor = amountMinor
          ..occurredAt = occurredAt.toUtc()
          ..note = note
          ..categoryId = categoryId,
      ),
    );
    return JournalOutcome(
      overspent: r.data!.warnings.contains(
        TransferResultWarningsEnum.CELL_OVERSPENT,
      ),
    );
  }

  @override
  Future<JournalDetail> updateJournal(
    String id, {
    required String note,
    String? categoryId,
  }) async => (await _api.getJournalsApi().updateJournal(
    id: id,
    journalUpdate: JournalUpdate(
      (b) => b
        ..note = note
        ..categoryId = categoryId,
    ),
  )).data!;

  @override
  Future<MonthReport> monthReport(int year, int month) =>
      // Day 0 of the next month is the last day of this one.
      flow(DateTime(year, month), DateTime(year, month + 1, 0));

  @override
  Future<MonthReport> flow(
    DateTime from,
    DateTime to, {
    String? accountId,
  }) async {
    final r = (await _api.getReportsApi().getReportCashflow(
      accountId: accountId,
      from: from.toDate(),
      to: to.toDate(),
      granularity: 'month',
    )).data!;
    return MonthReport(
      currency: r.currency.name,
      inflowMinor: r.series.fold(0, (sum, p) => sum + p.inflowMinor),
      outflowMinor: r.series.fold(0, (sum, p) => sum + p.outflowMinor),
      foreignExcluded: r.foreignCurrencyExcluded,
      excludedCount: r.excludedJournalCount,
      approximated: r.approximated,
    );
  }

  @override
  Future<CategoryReport> categoryReport(
    DateTime from,
    DateTime to, {
    String? accountId,
    bool income = false,
  }) async {
    final r = (await _api.getReportsApi().getReportCategories(
      accountId: accountId,
      type: income ? 'INCOME' : null,
      from: from.toDate(),
      to: to.toDate(),
    )).data!;
    return CategoryReport(
      currency: r.currency.name,
      items: [
        for (final i in r.items) (code: i.category, spentMinor: i.spentMinor),
      ],
      foreignExcluded: r.foreignCurrencyExcluded,
      excludedCount: r.excludedJournalCount,
      approximated: r.approximated,
    );
  }

  @override
  Future<DailySpending> dailySpending(int year, int month) async {
    final from = DateTime(year, month - 1);
    final now = DateTime.now();
    final last = DateTime(year, month + 1, 0);
    final to = now.isBefore(last) ? now : last;
    final r = (await _api.getReportsApi().getReportCashflow(
      from: Date(from.year, from.month, 1),
      to: Date(to.year, to.month, to.day),
      granularity: 'day',
    )).data!;
    List<int> of(int m) => [
      for (final p in r.series)
        if (p.start.month == m) p.outflowMinor,
    ];
    return DailySpending(
      currency: r.currency.name,
      days: of(month),
      before: of(from.month),
      approximated: r.approximated,
      foreignExcluded: r.foreignCurrencyExcluded,
      excludedCount: r.excludedJournalCount,
    );
  }

  @override
  Future<Streak> streak(int year, int month) async {
    final from = DateTime(year, month, -5);
    final to = DateTime(year, month + 1, 6);
    final r = (await _api.getReportsApi().getReportStreak(
      from: Date(from.year, from.month, from.day),
      to: Date(to.year, to.month, to.day),
    )).data!;
    DateTime day(Date d) => DateTime(d.year, d.month, d.day);
    return Streak(
      today: day(r.today),
      current: r.currentDays,
      longest: r.longestDays,
      total: r.totalDays,
      days: {for (final d in r.days) day(d)},
    );
  }

  @override
  Future<MonthTrend> monthTrend(int year, int month) async {
    final from = DateTime(year, month - 5);
    final r = (await _api.getReportsApi().getReportCashflow(
      from: Date(from.year, from.month, 1),
      to: Date(year, month, DateTime(year, month + 1, 0).day),
      granularity: 'month',
    )).data!;
    return MonthTrend(
      currency: r.currency.name,
      approximated: r.approximated,
      months: [
        for (final p in r.series)
          MonthFlow(p.start.year, p.start.month, p.inflowMinor, p.outflowMinor),
      ],
    );
  }

  @override
  Future<RatioReport> ratioReport() async {
    final r = (await _api.getReportsApi().getReportRatio()).data!;
    return RatioReport(
      currency: r.currency.name,
      kinds: [
        for (final k in r.kinds)
          RatioKind(
            EnvelopeKind.valueOf(k.kind.name),
            k.spentMinor,
            k.shareTenths,
            k.targetPercent,
          ),
      ],
      unassignedMinor: r.unassignedMinor,
      foreignExcluded: r.foreignCurrencyExcluded,
      excludedCount: r.excludedJournalCount,
      approximated: r.approximated,
    );
  }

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
    final page = (await _api.getJournalsApi().listJournals(
      accountId: accountId,
      cursor: cursor,
      from: from?.toDate(),
      to: to?.toDate(),
      limit: limit,
      spentOn: spentOn?.join(','),
      earnedOn: earnedOn?.join(','),
      type: type,
      q: search,
      qCategories: searchCategories?.join(','),
    )).data!;
    return (items: page.items.toList(), nextCursor: page.nextCursor);
  }

  @override
  Future<List<JournalCategory>> categories() async {
    final catalog =
        (await _api.getOnboardingApi().getOnboardingCatalog()).data!;
    return [
      for (final c in catalog.categories)
        (
          id: c.id,
          code: c.code,
          income: c.type == CatalogCategoryTypeEnum.INCOME,
        ),
    ];
  }

  @override
  Future<MoneyView> load() async {
    // Future.wait rethrows the first DioException as it is; a record's
    // `.wait` would wrap it.
    final [
      accounts,
      envelopes,
      current,
      summary,
      journals,
    ] = await Future.wait<Response<Object?>>([
      _accounts.listAccounts(),
      _api.getEnvelopesApi().listEnvelopes(),
      _api.getBudgetApi().getCurrentBudget(),
      _api.getReportsApi().getReportSummary(),
      // The first page (20); Activity asks for the rest.
      _api.getJournalsApi().listJournals(),
    ]);
    final list = accounts.data! as AccountList;

    // Cells come with one Wallet and its Pockets; a tracking Wallet has none.
    final budgeted = [
      for (final g in list.groups)
        for (final a in g.accounts)
          if (a.isBudgeted) a.id,
    ];
    final details = await Future.wait([
      for (final id in budgeted) _accounts.getAccount(id: id),
    ]);
    final cells = <String, Iterable<AccountCell>>{};
    for (final d in details) {
      final wallet = d.data!;
      cells[wallet.id] = wallet.cells ?? const [];
      for (final p in wallet.pockets ?? const <Account>[]) {
        cells[p.id] = p.cells ?? const [];
      }
    }
    final view = moneyViewOf(
      accounts: list,
      envelopes: envelopes.data! as EnvelopeList,
      cells: cells,
      current: current.data! as CurrentBudget,
      summary: summary.data! as ReportSummary,
    );
    final page = journals.data! as JournalList;
    return view.copyWith(
      activity: activityOf(page.items.toList(), view),
      activityCursor: page.nextCursor,
    );
  }

  @override
  Future<JournalOutcome> allocate({
    required String accountId,
    required List<BudgetShare> lines,
    required String idempotencyKey,
    required DateTime occurredAt,
  }) async {
    final response = await _api.getAllocationsApi().createAllocation(
      idempotencyKey: idempotencyKey,
      allocationCreate: AllocationCreate(
        (b) => b
          ..accountId = accountId
          ..occurredAt = occurredAt.toUtc()
          ..lines.replace([
            for (final l in lines)
              AllocationLine(
                (x) => x
                  ..envelopeId = l.budgetId
                  ..amountMinor = l.amountMinor,
              ),
          ]),
      ),
    );
    // An allocation moves money inside one account: no cell can end below zero.
    return JournalOutcome(overspent: false, journalId: response.data!.id);
  }

  @override
  Future<void> createBudget({
    required String name,
    required String kind,
    required String period,
    int? limitMinor,
    String? icon,
    String? categoryId,
  }) async {
    await _api.getEnvelopesApi().createEnvelope(
      envelopeCreate: EnvelopeCreate(
        (b) => b
          ..name = name
          ..kind = EnvelopeKind.valueOf(kind)
          ..budgetPeriod = BudgetPeriod.valueOf(period)
          ..budgetLimitMinor = limitMinor
          ..icon = icon
          ..defaultCategoryId = categoryId,
      ),
    );
  }

  @override
  Future<String> createTarget({
    required String name,
    required int targetMinor,
    required DateTime targetDate,
    List<GoalPart> parts = const [],
  }) async {
    final response = await _api.getEnvelopesApi().createEnvelope(
      envelopeCreate: EnvelopeCreate((b) {
        b
          ..name = name
          ..kind = EnvelopeKind.SAVINGS
          ..targetMinor = targetMinor
          ..targetDate = targetDate.toDate();
        if (parts.isNotEmpty) b.targetParts.replace(_parts(parts));
      }),
    );
    return response.data!.id;
  }

  @override
  Future<List<BudgetShare>> lastAllocation(String accountId) async {
    final response = await _api.getAllocationsApi().getLastAllocation(
      accountId: accountId,
    );
    return [
      for (final l in response.data!.lines)
        BudgetShare(budgetId: l.envelopeId, amountMinor: l.amountMinor),
    ];
  }

  @override
  Future<List<Shortfall>> shortfalls(String accountId) async {
    final response = await _api.getAllocationsApi().getAllocationShortfalls(
      accountId: accountId,
    );
    return [
      for (final s in response.data!.items)
        Shortfall(
          budgetId: s.envelopeId,
          suggestedMinor: s.suggestedMinor,
          basis: s.basis == AllocationShortfallBasisEnum.TARGET
              ? ShortfallBasis.target
              : ShortfallBasis.limit,
        ),
    ];
  }

  @override
  Future<JournalOutcome> income({
    required String accountId,
    required int amountMinor,
    required String idempotencyKey,
    required DateTime occurredAt,
    String? note,
    String? categoryId,
  }) async {
    final response = await _api.getJournalsApi().createIncome(
      idempotencyKey: idempotencyKey,
      incomeCreate: IncomeCreate(
        (b) => b
          ..accountId = accountId
          ..amountMinor = amountMinor
          ..occurredAt = occurredAt.toUtc()
          ..categoryId = categoryId
          ..note = note,
      ),
    );
    return JournalOutcome(
      journalId: response.data!.journal.id,
      overspent: response.data!.warnings.contains(
        JournalResultWarningsEnum.CELL_OVERSPENT,
      ),
    );
  }

  @override
  Future<JournalOutcome> expense({
    required String accountId,
    String? budgetId,
    required int amountMinor,
    required String idempotencyKey,
    required DateTime occurredAt,
    String? note,
    String? categoryId,
  }) async {
    final response = await _api.getJournalsApi().createExpense(
      idempotencyKey: idempotencyKey,
      expenseCreate: ExpenseCreate(
        (b) => b
          ..accountId = accountId
          ..envelopeId = budgetId
          ..amountMinor = amountMinor
          ..occurredAt = occurredAt.toUtc()
          ..categoryId = categoryId
          ..note = note,
      ),
    );
    return JournalOutcome(
      journalId: response.data!.journal.id,
      overspent: response.data!.warnings.contains(
        JournalResultWarningsEnum.CELL_OVERSPENT,
      ),
    );
  }

  @override
  Future<JournalOutcome> transferBudgets({
    required String accountId,
    required String fromBudgetId,
    required String toBudgetId,
    required int amountMinor,
    required String idempotencyKey,
    required DateTime occurredAt,
    String? note,
  }) async {
    final response = await _api.getTransfersApi().createEnvelopeTransfer(
      idempotencyKey: idempotencyKey,
      envelopeTransferCreate: EnvelopeTransferCreate(
        (b) => b
          ..accountId = accountId
          ..fromEnvelopeId = fromBudgetId
          ..toEnvelopeId = toBudgetId
          ..amountMinor = amountMinor
          ..occurredAt = occurredAt.toUtc()
          ..note = note,
      ),
    );
    return JournalOutcome(
      journalId: response.data!.journal.id,
      overspent: response.data!.warnings.contains(
        TransferResultWarningsEnum.CELL_OVERSPENT,
      ),
    );
  }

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
  }) async {
    final response = await _api.getTransfersApi().createAccountTransfer(
      idempotencyKey: idempotencyKey,
      accountTransferCreate: AccountTransferCreate(
        (b) => b
          ..fromAccountId = fromAccountId
          ..fromEnvelopeId = fromBudgetId
          ..toAccountId = toAccountId
          ..toEnvelopeId = toBudgetId
          ..amountMinor = amountMinor
          ..occurredAt = occurredAt.toUtc()
          ..note = note,
      ),
    );
    return JournalOutcome(
      journalId: response.data!.journal.id,
      overspent: response.data!.warnings.contains(
        TransferResultWarningsEnum.CELL_OVERSPENT,
      ),
    );
  }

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
  }) async {
    final response = await _api.getTransfersApi().createFxTransfer(
      idempotencyKey: idempotencyKey,
      fxTransferCreate: FxTransferCreate(
        (b) => b
          ..fromAccountId = fromAccountId
          ..fromEnvelopeId = fromBudgetId
          ..toAccountId = toAccountId
          ..toEnvelopeId = toBudgetId
          ..amountOutMinor = amountOutMinor
          ..amountInMinor = amountInMinor
          ..occurredAt = occurredAt.toUtc()
          ..note = note,
      ),
    );
    final warnings = response.data!.warnings;
    return JournalOutcome(
      journalId: response.data!.journal.id,
      overspent: warnings.contains(TransferResultWarningsEnum.CELL_OVERSPENT),
      fxDeviation: warnings.contains(
        TransferResultWarningsEnum.FX_RATE_DEVIATION,
      ),
    );
  }
}

final moneyRepositoryProvider = Provider<MoneyRepository>(
  (ref) => ApiMoneyRepository(ref.watch(simpulApiProvider)),
);

Iterable<api.GoalPart> _parts(List<GoalPart> parts) => [
  for (final p in parts)
    api.GoalPart(
      (b) => b
        ..name = p.name
        ..amountMinor = p.amountMinor
        ..paid = p.paid ? true : null,
    ),
];
