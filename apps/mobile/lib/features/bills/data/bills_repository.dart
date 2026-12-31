import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:simpul_api/simpul_api.dart' as api;

import '../../../core/api_client.dart';
import '../domain/bill.dart';
import 'bills_mapper.dart';

/// The Bills screens depend on this only. Failures are the generated
/// client's `DioException`; read them with `problemCode` and `fieldErrors`:
/// `LIMIT_REACHED`, `ARCHIVED`, `RECURRING_PAUSED`, `VERSION_CONFLICT`,
/// `ENVELOPE_NOT_ALLOWED`, `NOT_FOUND`.
abstract interface class BillsRepository {
  Future<BillList> list();

  Future<Bill> create(BillInput input);

  Future<Bill> update(String id, BillEdit edit);

  Future<Bill> setActive(String id, bool active);

  Future<void> delete(String id);

  /// Records the payment or receipt and moves the due date one occurrence on.
  /// [occurredAt] is part of the body the server hashes with the
  /// `Idempotency-Key`: a retry must send the same instant to replay.
  Future<void> settle(
    String id, {
    required int amountMinor,
    required DateTime occurredAt,
    required String idempotencyKey,
  });
}

class ApiBillsRepository implements BillsRepository {
  ApiBillsRepository(this._api);

  // The shared dio sends X-Client on every call, so `xClient` stays unset.
  final api.SimpulApi _api;

  api.RecurringApi get _recurring => _api.getRecurringApi();

  @override
  Future<BillList> list() async {
    final response = await _recurring.listRecurringItems();
    final data = response.data!;
    final bills = [for (final i in data.items) billOf(i)];
    return BillList(
      bills: bills,
      monthlyTotalMinor: data.monthlyTotalMinor,
      excludesForeign: data.monthlyTotalExcludesForeign,
      currency: data.currency.name,
      // shortcut: the server keeps no payment list here; the last settle of
      // each expense counts at the item's amount, once. Read the journals
      // when Reports show what was paid.
      paid: [
        for (final b in bills)
          if (b.kind == BillKind.expense && b.lastSettledAt != null)
            (
              bill: b,
              amountMinor: b.amountMinor,
              on: b.lastSettledAt!.toLocal(),
            ),
      ],
    );
  }

  @override
  Future<Bill> create(BillInput i) async {
    final response = await _recurring.createRecurringItem(
      recurringItemCreate: api.RecurringItemCreate(
        (b) => b
          ..kind = i.kind == BillKind.income
              ? api.RecurringKind.INCOME
              : api.RecurringKind.EXPENSE
          ..name = i.name
          ..amountMinor = i.amountMinor
          ..accountId = i.accountId
          ..envelopeId = i.budgetId
          ..categoryId = i.categoryId
          ..note = i.note
          ..cycle = apiCycleOf(i.cycle)
          ..anchorDate = api.Date(
            i.anchorDate.year,
            i.anchorDate.month,
            i.anchorDate.day,
          ),
      ),
    );
    return billOf(response.data!);
  }

  @override
  Future<Bill> update(String id, BillEdit e) async {
    final a = e.anchorDate;
    final response = await _recurring.updateRecurringItem(
      id: id,
      recurringItemUpdate: api.RecurringItemUpdate(
        (b) => b
          ..name = e.name
          ..amountMinor = e.amountMinor
          ..envelopeId = e.budgetId
          ..categoryId = e.categoryId
          ..note = e.note
          ..cycle = apiCycleOf(e.cycle)
          ..anchorDate = a == null ? null : api.Date(a.year, a.month, a.day),
      ),
    );
    return billOf(response.data!);
  }

  @override
  Future<Bill> setActive(String id, bool active) async {
    final response = await _recurring.updateRecurringItem(
      id: id,
      recurringItemUpdate: api.RecurringItemUpdate((b) => b..isActive = active),
    );
    return billOf(response.data!);
  }

  @override
  Future<void> delete(String id) => _recurring.deleteRecurringItem(id: id);

  @override
  Future<void> settle(
    String id, {
    required int amountMinor,
    required DateTime occurredAt,
    required String idempotencyKey,
  }) => _recurring.settleRecurringItem(
    id: id,
    idempotencyKey: idempotencyKey,
    recurringSettle: api.RecurringSettle(
      (b) => b
        ..amountMinor = amountMinor
        ..occurredAt = occurredAt.toUtc(),
    ),
  );
}

/// The server's repository. Widget tests override this one; the sample data
/// swaps it out one level up (`billsRepositoryProvider`).
final billsApiRepositoryProvider = Provider<BillsRepository>(
  (ref) => ApiBillsRepository(ref.watch(simpulApiProvider)),
);
