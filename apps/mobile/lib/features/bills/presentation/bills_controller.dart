import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api_error.dart';
import '../../../core/idempotency_key.dart';
import '../../auth/presentation/session_controller.dart';
import '../../money_view/money_view_provider.dart';
import '../data/bills_repository.dart';
import '../data/sample_bills_repository.dart';
import '../domain/bill.dart';

/// Today, replaceable in tests.
final billsClockProvider = Provider<DateTime Function()>((_) => DateTime.now);

class BillsState {
  const BillsState({
    this.bills = const [],
    this.monthlyTotalMinor = 0,
    this.excludesForeign = false,
    this.paid = const [],
    this.currency = 'IDR',
  });

  final List<Bill> bills;

  /// The base currency of the totals.
  final String currency;

  /// What the active expenses cost a month (FR-REC-02).
  final int monthlyTotalMinor;
  final bool excludesForeign;

  /// Every expense settled, in any currency.
  final List<Payment> paid;

  BillsState copyWith({List<Bill>? bills, List<Payment>? paid}) => BillsState(
    bills: bills ?? this.bills,
    monthlyTotalMinor: monthlyTotalMinor,
    excludesForeign: excludesForeign,
    paid: paid ?? this.paid,
    currency: currency,
  );

  /// What was paid from [first] up to [end], the last one first.
  List<Payment> paymentsIn(DateTime first, DateTime end) => [
    for (final p in paid)
      if (!p.on.isBefore(first) && p.on.isBefore(end)) p,
  ]..sort((a, b) => b.on.compareTo(a.on));

  /// The sum of it in the base currency.
  int paidIn(DateTime first, DateTime end) => paymentsIn(first, end)
      .where((p) => p.bill.currency == currency)
      .fold(0, (sum, p) => sum + p.amountMinor);
}

/// Bills have data to read: an onboarded user on the server, or a demo on
/// sample data. Signed out, or still in setup, there is nothing to ask for.
final billsEnabledProvider = Provider<bool>(
  (ref) =>
      ref.watch(serverUserProvider) != null || ref.watch(sampleDataProvider),
);

/// A demo on sample data keeps its items in memory and never calls the
/// server (D-75); everyone else goes to the API.
final billsRepositoryProvider = Provider<BillsRepository>((ref) {
  if (!ref.watch(sampleDataProvider)) {
    return ref.watch(billsApiRepositoryProvider);
  }
  final now = ref.read(billsClockProvider);
  final today = DateUtils.dateOnly(now());
  final seed = _sample(today);
  return SampleBillsRepository(
    seed: seed,
    now: now,
    paid: [
      for (final b in seed)
        if (b.id == 'bpjs') (bill: b, amountMinor: b.amountMinor, on: today),
    ],
  );
});

/// Failures that say the item on screen is not what the server holds.
const _gone = {'VERSION_CONFLICT', 'ARCHIVED', 'NOT_FOUND', 'RECURRING_PAUSED'};

/// The user's recurring items. Writes throw the repository's `DioException`
/// for the screen to read; when it says the item changed, the list reloads
/// first.
class BillsController extends AsyncNotifier<BillsState> {
  BillsController(this.userId);

  /// Whose data this is: a rebuild keeps the previous value, which must never
  /// be another user's or Space's.
  final String? userId;

  /// The key and instant of a settle that has not succeeded yet, by what
  /// was asked: a retry replays instead of settling twice.
  final _attempts = <Object, ({String key, DateTime at})>{};

  @override
  Future<BillsState> build() async {
    // Left behind by a switch or a sign-out: asking now would answer with
    // someone else's list.
    final now = ref.watch(sessionUserProvider);
    if (userId == null || now != userId) return const BillsState();
    _attempts.clear();
    if (!ref.watch(billsEnabledProvider)) return const BillsState();
    return _stateOf(await ref.watch(billsRepositoryProvider).list());
  }

  BillsRepository get _repo => ref.read(billsRepositoryProvider);

  BillsState _stateOf(BillList list) => BillsState(
    bills: list.bills,
    monthlyTotalMinor: list.monthlyTotalMinor,
    excludesForeign: list.excludesForeign,
    paid: list.paid,
    currency: list.currency,
  );

  Future<void> _reload() async =>
      state = AsyncData(_stateOf(await _repo.list()));

  /// Runs [call], then reads the list again. When that read fails the write
  /// still worked: [local] applies it to the list on screen, so nothing asks
  /// the user to repeat it. A failure that says the item changed reloads
  /// before it is rethrown.
  Future<void> _write<T>(
    Future<T> Function() call,
    BillsState Function(BillsState state, T result) local,
  ) async {
    final T result;
    try {
      result = await call();
    } catch (e) {
      if (_gone.contains(problemCode(e))) {
        try {
          await _reload();
        } catch (_) {
          // The write error is the one to show.
        }
      }
      rethrow;
    }
    try {
      await _reload();
    } catch (_) {
      final now = state.value;
      if (now != null) state = AsyncData(local(now, result));
    }
  }

  Future<void> create(BillInput input) => _write(
    () => _repo.create(input),
    (s, made) => s.copyWith(bills: [...s.bills, made]),
  );

  Future<void> edit(Bill bill, BillEdit edit) => _write(
    () => _repo.update(bill.id, edit),
    (s, changed) => s.copyWith(
      bills: [for (final b in s.bills) b.id == changed.id ? changed : b],
    ),
  );

  Future<void> setActive(Bill bill, bool active) => _write(
    () => _repo.setActive(bill.id, active),
    (s, changed) => s.copyWith(
      bills: [for (final b in s.bills) b.id == changed.id ? changed : b],
    ),
  );

  Future<void> remove(Bill bill) => _write(
    () => _repo.delete(bill.id),
    (s, _) => s.copyWith(
      bills: [
        for (final b in s.bills)
          if (b.id != bill.id) b,
      ],
    ),
  );

  /// Settles [bill] for [amountMinor] on [on] and moves it one cycle on
  /// (FR-REC-03).
  Future<void> settle(Bill bill, int amountMinor, DateTime on) {
    final asked = (bill.id, bill.nextDue, amountMinor, on);
    final attempt = _attempts.putIfAbsent(
      asked,
      () => (key: newIdempotencyKey(), at: _instant(on)),
    );
    return _write(
      () async {
        try {
          await _repo.settle(
            bill.id,
            amountMinor: amountMinor,
            occurredAt: attempt.at,
            idempotencyKey: attempt.key,
          );
        } finally {
          // A settle posts a journal, and a failed one may have committed.
          ref.invalidate(serverMoneyProvider);
        }
        _attempts.remove(asked);
      },
      (s, _) => s.copyWith(
        bills: [
          for (final b in s.bills)
            b.id == bill.id ? b.copyWith(nextDue: b.nextAfter()) : b,
        ],
        paid: [
          ...s.paid,
          if (bill.kind == BillKind.expense)
            (bill: bill, amountMinor: amountMinor, on: on),
        ],
      ),
    );
  }

  /// Today is now; another day is noon of that day, away from the day's
  /// edges in any time zone.
  DateTime _instant(DateTime on) {
    final now = ref.read(billsClockProvider)();
    return DateUtils.isSameDay(on, now)
        ? now
        : DateTime(on.year, on.month, on.day, 12);
  }
}

final billsProvider =
    AsyncNotifierProvider.family<BillsController, BillsState, String?>(
      BillsController.new,
      // The screens offer a retry; no silent retries behind it.
      retry: (_, _) => null,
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
    monthlyEquivalentMinor: amount,
  );
  return [
    bill('internet', 'Internet', 350000, day(-3)),
    bill('listrik', 'Listrik', 320000, day(1)),
    bill('streaming', 'Streaming', 69000, day(10)),
    bill('bpjs', 'BPJS', 150000, day(33)),
    bill('gaji', 'Gaji', 7500000, day(17), kind: BillKind.income),
  ];
}
