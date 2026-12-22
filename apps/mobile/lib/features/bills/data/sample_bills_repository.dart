import '../domain/bill.dart';
import 'bills_repository.dart';

/// A demo on sample data keeps its recurring items here and never calls the
/// server (D-75).
class SampleBillsRepository implements BillsRepository {
  SampleBillsRepository({
    required List<Bill> seed,
    required this.now,
    List<({int amountMinor, DateTime on})> paid = const [],
  }) : _bills = [...seed],
       paid = [...paid];

  final DateTime Function() now;
  final List<Bill> _bills;
  var _seq = 0;

  /// Every expense settled, with the day it was paid.
  final List<({int amountMinor, DateTime on})> paid;

  @override
  Future<BillList> list() async => BillList(
    bills: [..._bills],
    monthlyTotalMinor: _bills
        .where((b) => b.active && b.kind == BillKind.expense)
        .fold(0, (sum, b) => sum + (b.monthlyEquivalentMinor ?? 0)),
    paid: [...paid],
  );

  @override
  Future<Bill> create(BillInput i) async {
    final made = Bill(
      id: 'bill-${_seq++}',
      name: i.name,
      kind: i.kind,
      amountMinor: i.amountMinor,
      cycle: i.cycle,
      nextDue: i.anchorDate,
      anchorDay: i.anchorDate.day,
      accountId: i.accountId,
      budgetId: i.budgetId,
      monthlyEquivalentMinor: _monthly(i.amountMinor, i.cycle),
      currency: i.currency,
    );
    _bills.add(made);
    return made;
  }

  @override
  Future<Bill> update(String id, BillEdit e) async {
    final i = _bills.indexWhere((b) => b.id == id);
    final old = _bills[i];
    final anchor = e.anchorDate;
    return _bills[i] = Bill(
      id: id,
      name: e.name,
      kind: old.kind,
      amountMinor: e.amountMinor,
      cycle: e.cycle,
      nextDue: anchor ?? old.nextDue,
      anchorDay: anchor?.day ?? old.anchorDay,
      accountId: old.accountId,
      budgetId: e.budgetId ?? old.budgetId,
      active: old.active,
      monthlyEquivalentMinor: _monthly(e.amountMinor, e.cycle),
      lastSettledAt: old.lastSettledAt,
      currency: old.currency,
    );
  }

  @override
  Future<Bill> setActive(String id, bool active) async {
    final i = _bills.indexWhere((b) => b.id == id);
    return _bills[i] = _bills[i].copyWith(active: active);
  }

  @override
  Future<void> delete(String id) async => _bills.removeWhere((b) => b.id == id);

  @override
  Future<void> settle(
    String id, {
    required int amountMinor,
    required DateTime occurredAt,
    required String idempotencyKey,
  }) async {
    final i = _bills.indexWhere((b) => b.id == id);
    if (i < 0) return;
    final bill = _bills[i];
    _bills[i] = bill.copyWith(nextDue: bill.nextAfter());
    if (bill.kind == BillKind.expense) {
      paid.add((amountMinor: amountMinor, on: occurredAt));
    }
  }
}

/// Multiplies first and divides last (BR-34).
int _monthly(int amount, BillCycle cycle) => switch (cycle) {
  BillCycle.weekly => amount * 52 ~/ 12,
  BillCycle.biweekly => amount * 26 ~/ 12,
  BillCycle.monthly => amount,
  BillCycle.quarterly => amount ~/ 3,
  BillCycle.yearly => amount ~/ 12,
};
