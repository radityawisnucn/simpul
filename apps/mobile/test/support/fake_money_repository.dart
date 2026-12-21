import 'dart:async';

import 'package:simpul/features/allocate/domain/allocation.dart';
import 'package:simpul/features/money/data/money_repository.dart';
import 'package:simpul/features/money_view/money_view.dart';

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

  /// What [lastAllocation] and [shortfalls] answer.
  List<BudgetShare> last = const [];
  List<Shortfall> suggestions = const [];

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
    return JournalOutcome(overspent: overspent, fxDeviation: fxDeviation);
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

  /// What [createTarget] answers; it throws [createError] when set.
  var createdId = 'e-new';
  Object? createError;
  final created = <Map<String, Object?>>[];

  @override
  Future<String> createTarget({
    required String name,
    required int targetMinor,
    required DateTime targetDate,
  }) async {
    created.add({
      'name': name,
      'targetMinor': targetMinor,
      'targetDate': targetDate,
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
  }) => _record('income', idempotencyKey, occurredAt, {
    'accountId': accountId,
    'amountMinor': amountMinor,
    'note': note,
  });

  @override
  Future<JournalOutcome> expense({
    required String accountId,
    String? budgetId,
    required int amountMinor,
    required String idempotencyKey,
    required DateTime occurredAt,
    String? note,
  }) => _record('expense', idempotencyKey, occurredAt, {
    'accountId': accountId,
    'budgetId': budgetId,
    'amountMinor': amountMinor,
    'note': note,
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
