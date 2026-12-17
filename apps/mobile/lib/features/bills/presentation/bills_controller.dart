import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/presentation/session_controller.dart';
import '../../money_view/money_view_provider.dart';
import '../domain/bill.dart';

/// Today, replaceable in tests.
final billsClockProvider = Provider<DateTime Function()>((_) => DateTime.now);

class BillsState {
  const BillsState({this.bills = const [], this.paidMinor = 0});

  final List<Bill> bills;

  /// Expenses settled this month.
  final int paidMinor;
}

/// Recurring items kept in memory until TKT-16 brings the endpoint. A demo
/// user who took the sample data sees the sample; everyone else starts empty.
class BillsController extends Notifier<BillsState> {
  var _seq = 0;

  @override
  BillsState build() {
    ref.watch(sessionControllerProvider.select((s) => s.value?.id));
    if (!ref.watch(sampleDataProvider)) return const BillsState();
    return BillsState(bills: _sample(_today()), paidMinor: 270000);
  }

  DateTime _today() => DateUtils.dateOnly(ref.read(billsClockProvider)());

  void add(Bill bill) => state = BillsState(
    bills: [...state.bills, bill],
    paidMinor: state.paidMinor,
  );

  String newId() => 'bill-${_seq++}';

  /// Settles [id] for [amountMinor] and moves it one cycle on (FR-REC-03).
  void markPaid(String id, int amountMinor) {
    final bills = [
      for (final b in state.bills)
        b.id == id ? b.copyWith(nextDue: b.nextAfter()) : b,
    ];
    final paid = state.bills.firstWhere((b) => b.id == id);
    state = BillsState(
      bills: bills,
      paidMinor:
          state.paidMinor + (paid.kind == BillKind.expense ? amountMinor : 0),
    );
  }
}

final billsProvider = NotifierProvider<BillsController, BillsState>(
  BillsController.new,
);

List<Bill> _sample(DateTime today) {
  DateTime day(int n) => DateTime(today.year, today.month, today.day + n);
  Bill bill(
    String id,
    String name,
    int amount,
    DateTime due, {
    BillKind kind = BillKind.expense,
  }) => Bill(
    id: id,
    name: name,
    kind: kind,
    amountMinor: amount,
    cycle: BillCycle.monthly,
    nextDue: due,
  );
  return [
    bill('internet', 'Internet', 350000, day(-3)),
    bill('listrik', 'Listrik', 320000, day(1)),
    bill('streaming', 'Streaming', 69000, day(10)),
    bill('bpjs', 'BPJS', 150000, day(33)),
    bill('gaji', 'Gaji', 7500000, day(17), kind: BillKind.income),
  ];
}
