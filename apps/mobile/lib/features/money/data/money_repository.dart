import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:simpul_api/simpul_api.dart';

import '../../../core/api_client.dart';
import '../../money_view/activity_record.dart';
import '../../money_view/money_view.dart';
import 'money_mapper.dart';

/// What a recorded journal answers with.
class JournalOutcome {
  const JournalOutcome({required this.overspent});

  /// The source cell ended below zero; allowed (BR-03), shown as a warning.
  final bool overspent;
}

/// The money screens depend on this only. Failures are the generated
/// client's `DioException`; read them with `problemCode` and `fieldErrors`.
/// [occurredAt] is part of the body the server hashes with the
/// `Idempotency-Key`: a retry must send the same instant to replay.
abstract interface class MoneyRepository {
  Future<MoneyView> load();

  /// The newest journals as activity rows, oldest first, named from [view].
  // shortcut: the first page only (20), add a cursor when Activity scrolls.
  Future<List<ActivityRecord>> history(MoneyView view);

  Future<JournalOutcome> income({
    required String accountId,
    required int amountMinor,
    required String idempotencyKey,
    required DateTime occurredAt,
    String? note,
  });

  /// A null [budgetId] takes from Free Funds.
  Future<JournalOutcome> expense({
    required String accountId,
    String? budgetId,
    required int amountMinor,
    required String idempotencyKey,
    required DateTime occurredAt,
    String? note,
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
}

class ApiMoneyRepository implements MoneyRepository {
  ApiMoneyRepository(this._api);

  // The shared dio sends X-Client on every call, so `xClient` stays unset.
  final SimpulApi _api;

  AccountsApi get _accounts => _api.getAccountsApi();

  @override
  Future<MoneyView> load() async {
    // Future.wait rethrows the first DioException as it is; a record's
    // `.wait` would wrap it.
    final [
      accounts,
      envelopes,
      current,
      summary,
    ] = await Future.wait<Response<Object?>>([
      _accounts.listAccounts(),
      _api.getEnvelopesApi().listEnvelopes(),
      _api.getBudgetApi().getCurrentBudget(),
      _api.getReportsApi().getReportSummary(),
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
    return moneyViewOf(
      accounts: list,
      envelopes: envelopes.data! as EnvelopeList,
      cells: cells,
      current: current.data! as CurrentBudget,
      summary: summary.data! as ReportSummary,
    );
  }

  @override
  Future<List<ActivityRecord>> history(MoneyView view) async {
    final response = await _api.getJournalsApi().listJournals();
    return activityOf(response.data!.items.toList(), view);
  }

  @override
  Future<JournalOutcome> income({
    required String accountId,
    required int amountMinor,
    required String idempotencyKey,
    required DateTime occurredAt,
    String? note,
  }) async {
    final response = await _api.getJournalsApi().createIncome(
      idempotencyKey: idempotencyKey,
      incomeCreate: IncomeCreate(
        (b) => b
          ..accountId = accountId
          ..amountMinor = amountMinor
          ..occurredAt = occurredAt.toUtc()
          ..note = note,
      ),
    );
    return JournalOutcome(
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
  }) async {
    final response = await _api.getJournalsApi().createExpense(
      idempotencyKey: idempotencyKey,
      expenseCreate: ExpenseCreate(
        (b) => b
          ..accountId = accountId
          ..envelopeId = budgetId
          ..amountMinor = amountMinor
          ..occurredAt = occurredAt.toUtc()
          ..note = note,
      ),
    );
    return JournalOutcome(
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
      overspent: response.data!.warnings.contains(
        TransferResultWarningsEnum.CELL_OVERSPENT,
      ),
    );
  }
}

final moneyRepositoryProvider = Provider<MoneyRepository>(
  (ref) => ApiMoneyRepository(ref.watch(simpulApiProvider)),
);
