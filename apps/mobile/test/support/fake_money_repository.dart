import 'dart:async';

import 'package:simpul/features/money/data/money_repository.dart';
import 'package:simpul/features/money_view/money_view.dart';

/// Answers [load] with [view], or throws [error]; [gate] holds the answer.
class FakeMoneyRepository implements MoneyRepository {
  FakeMoneyRepository([this.view = MoneyView.empty]);

  MoneyView view;
  Object? error;
  Completer<void>? gate;
  var loads = 0;

  @override
  Future<MoneyView> load() async {
    loads++;
    await gate?.future;
    if (error case final e?) throw e;
    return view;
  }

  @override
  Future<JournalOutcome> income({
    required String accountId,
    required int amountMinor,
    required String idempotencyKey,
    String? note,
  }) => throw UnimplementedError();

  @override
  Future<JournalOutcome> expense({
    required String accountId,
    String? budgetId,
    required int amountMinor,
    required String idempotencyKey,
    String? note,
  }) => throw UnimplementedError();

  @override
  Future<JournalOutcome> transferBudgets({
    required String accountId,
    required String fromBudgetId,
    required String toBudgetId,
    required int amountMinor,
    required String idempotencyKey,
    String? note,
  }) => throw UnimplementedError();

  @override
  Future<JournalOutcome> transferAccounts({
    required String fromAccountId,
    String? fromBudgetId,
    required String toAccountId,
    String? toBudgetId,
    required int amountMinor,
    required String idempotencyKey,
    String? note,
  }) => throw UnimplementedError();
}
