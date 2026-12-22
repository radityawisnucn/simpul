import 'dart:async';

import 'package:simpul/features/bills/data/bills_repository.dart';
import 'package:simpul/features/bills/domain/bill.dart';

/// One write as the controller sent it.
typedef BillCall = ({
  String method,
  String id,
  int? amountMinor,
  DateTime? at,
  String? key,
});

/// Keeps [bills] like the server would. A call can fail with [listError] or
/// [writeError]; [settleError] fails only a settle; [gate] holds the list back.
class FakeBillsRepository implements BillsRepository {
  FakeBillsRepository({List<Bill> bills = const []}) : bills = [...bills];

  List<Bill> bills;
  int monthlyTotalMinor = 0;
  bool excludesForeign = false;
  List<({int amountMinor, DateTime on})> paid = [];
  Object? listError;
  Object? writeError;
  Object? settleError;
  Completer<void>? gate;

  /// Holds a create back, as a slow network would.
  Completer<void>? createGate;

  var lists = 0;
  final calls = <BillCall>[];
  BillInput? created;
  BillEdit? edited;
  var createCalls = 0;
  var _seq = 0;

  @override
  Future<BillList> list() async {
    lists++;
    await gate?.future;
    if (listError case final e?) throw e;
    return BillList(
      bills: [...bills],
      monthlyTotalMinor: monthlyTotalMinor,
      excludesForeign: excludesForeign,
      paid: [...paid],
    );
  }

  @override
  Future<Bill> create(BillInput input) async {
    createCalls++;
    created = input;
    await createGate?.future;
    if (writeError case final e?) throw e;
    final made = Bill(
      id: 'new-${_seq++}',
      name: input.name,
      kind: input.kind,
      amountMinor: input.amountMinor,
      cycle: input.cycle,
      nextDue: input.anchorDate,
      accountId: input.accountId,
      budgetId: input.budgetId,
      currency: input.currency,
    );
    bills.add(made);
    return made;
  }

  @override
  Future<Bill> update(String id, BillEdit edit) async {
    edited = edit;
    calls.add((
      method: 'update',
      id: id,
      amountMinor: edit.amountMinor,
      at: null,
      key: null,
    ));
    if (writeError case final e?) throw e;
    final i = bills.indexWhere((b) => b.id == id);
    final old = bills[i];
    return bills[i] = Bill(
      id: id,
      name: edit.name,
      kind: old.kind,
      amountMinor: edit.amountMinor,
      cycle: edit.cycle,
      nextDue: edit.anchorDate ?? old.nextDue,
      accountId: old.accountId,
      budgetId: edit.budgetId ?? old.budgetId,
      active: old.active,
      currency: old.currency,
    );
  }

  @override
  Future<Bill> setActive(String id, bool active) async {
    calls.add((
      method: 'setActive',
      id: id,
      amountMinor: null,
      at: null,
      key: null,
    ));
    if (writeError case final e?) throw e;
    final i = bills.indexWhere((b) => b.id == id);
    return bills[i] = bills[i].copyWith(active: active);
  }

  @override
  Future<void> delete(String id) async {
    calls.add((
      method: 'delete',
      id: id,
      amountMinor: null,
      at: null,
      key: null,
    ));
    if (writeError case final e?) throw e;
    bills.removeWhere((b) => b.id == id);
  }

  @override
  Future<void> settle(
    String id, {
    required int amountMinor,
    required DateTime occurredAt,
    required String idempotencyKey,
  }) async {
    calls.add((
      method: 'settle',
      id: id,
      amountMinor: amountMinor,
      at: occurredAt,
      key: idempotencyKey,
    ));
    if (settleError case final e?) throw e;
    final i = bills.indexWhere((b) => b.id == id);
    final bill = bills[i];
    bills[i] = bill.copyWith(nextDue: bill.nextAfter());
    if (bill.kind == BillKind.expense) {
      paid.add((amountMinor: amountMinor, on: occurredAt));
    }
  }
}
