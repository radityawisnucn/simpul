import 'dart:convert';

import 'package:flutter/material.dart' show DateUtils;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/locale_controller.dart' show localeStorageProvider;
import '../../auth/presentation/session_controller.dart';
import '../../money/data/money_repository.dart';
import '../../money_view/money_view_provider.dart';
import '../domain/bill_finder.dart';
import 'bills_controller.dart';

/// Names the user does not want to be asked about, kept on the device.
class WavedBills extends AsyncNotifier<Set<String>> {
  static const _key = 'bills_waved';

  @override
  Future<Set<String>> build() async {
    try {
      final saved = await ref.read(localeStorageProvider).read(key: _key);
      return {for (final n in jsonDecode(saved ?? '[]') as List) n as String};
    } on Object {
      // Unreadable storage: the question comes back, nothing is lost.
      return {};
    }
  }

  Future<void> wave(String name) async {
    final next = {...?state.value, name};
    state = AsyncData(next);
    try {
      await ref
          .read(localeStorageProvider)
          .write(key: _key, value: jsonEncode([...next]));
    } on Object {
      // Waved away for this session.
    }
  }
}

final wavedBillsProvider = AsyncNotifierProvider<WavedBills, Set<String>>(
  WavedBills.new,
);

/// The expenses of the last months with a name. Nothing when they cannot be
/// read: this is an offer, not a part of the page that can fail.
final _spentProvider = FutureProvider.autoDispose<List<Spent>>((ref) async {
  if (ref.watch(serverUserProvider) == null) return const [];
  final repo = ref.watch(moneyRepositoryProvider);
  final today = DateUtils.dateOnly(ref.watch(billsClockProvider)());
  final spent = <Spent>[];
  String? cursor;
  try {
    // shortcut: the newest 500 expenses; more than that in three months needs
    // the server to look.
    for (var page = 0; page < 5; page++) {
      final (:items, :nextCursor) = await repo.accountHistory(
        null,
        cursor: cursor,
        from: DateTime(today.year, today.month, today.day - finderDays),
        to: today,
        limit: 100,
        type: 'EXPENSE',
      );
      for (final j in items) {
        final note = j.note?.trim() ?? '';
        if (note.isEmpty || j.reversedAt != null || j.postings.isEmpty) {
          continue;
        }
        spent.add((
          name: note,
          amountMinor: j.postings.fold(0, (s, p) => s + p.amountMinor).abs(),
          currency: j.postings.first.currency.name,
          on: DateUtils.dateOnly(j.occurredAt.toLocal()),
        ));
      }
      if (nextCursor == null) break;
      cursor = nextCursor;
    }
  } on Object {
    return const [];
  }
  return spent;
}, retry: (_, _) => null);

/// What looks like a bill and is not one yet.
final foundBillsProvider = Provider.autoDispose<List<FoundBill>>((ref) {
  final bills = ref.watch(billsProvider(ref.watch(sessionUserProvider))).value;
  final waved = ref.watch(wavedBillsProvider).value;
  // Until both are known it could offer what is there or was waved away.
  if (bills == null || waved == null) return const [];
  return findBills(
    ref.watch(_spentProvider).value ?? const [],
    known: [for (final b in bills.bills) b.name, ...waved],
    today: ref.watch(billsClockProvider)(),
  );
});

/// Bills that cost something else than the list says.
final changedBillsProvider = Provider.autoDispose<List<ChangedBill>>((ref) {
  final bills = ref.watch(billsProvider(ref.watch(sessionUserProvider))).value;
  final waved = ref.watch(wavedBillsProvider).value;
  if (bills == null || waved == null) return const [];
  return changedBills(
    ref.watch(_spentProvider).value ?? const [],
    bills.bills,
    waved: waved,
  );
});
