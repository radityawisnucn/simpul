import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../bills/data/bills_repository.dart';
import '../../bills/domain/bill.dart';
import '../../bills/domain/bill_guess.dart';
import '../../cards/data/cards_repository.dart';
import '../../money/data/money_repository.dart';
import '../../wealth/data/wealth_repository.dart';
import '../domain/setup_draft.dart';

/// The first day on or after [today] that is the [day]th. A month without it
/// is passed over: starting on the 30th would keep the 30th for good (BR-36).
DateTime firstDue(int day, DateTime today) {
  final from = DateTime(today.year, today.month, today.day);
  for (var m = 0; ; m++) {
    final on = DateTime(from.year, from.month + m, day);
    if (on.day == day && !on.isBefore(from)) return on;
  }
}

typedef ExtrasState = ({int unsaved, bool sending});

/// Sends the bills, assets and member cards of a setup that was just saved
/// (ADR-0069). It never throws: what failed is counted and can be sent again.
///
/// Straight to the API: the app's own lists only open once setup is over.
class SetupExtras extends Notifier<ExtrasState> {
  SetupDraft _draft = const SetupDraft();
  var _accounts = const <String, String>{};
  final _done = <String>{};

  @override
  ExtrasState build() => (unsaved: 0, sending: false);

  Future<void> send(SetupDraft draft, Map<String, String> accounts) {
    _draft = draft;
    _accounts = accounts;
    _done.clear();
    return _send(again: false);
  }

  Future<void> retry() => _send(again: true);

  Future<void> _send({required bool again}) async {
    if (state.sending) return;
    final bills = ref.read(billsApiRepositoryProvider);
    final wealth = ref.read(wealthApiRepositoryProvider);
    final cards = ref.read(apiCardsRepositoryProvider);
    final (:activeBills, :activeAssets, :activeCards) = (
      activeBills: _draft.activeBills,
      activeAssets: _draft.activeAssets,
      activeCards: _draft.activeCards,
    );
    int left() => [
      ...activeBills.map((b) => b.id),
      ...activeAssets.map((a) => a.id),
      ...activeCards.map((c) => c.id),
    ].where((id) => !_done.contains(id)).length;
    if (left() == 0) return;
    state = (unsaved: left(), sending: true);

    // A lost answer may have been a success, and these calls have no key: what
    // is there by name is not sent twice.
    Future<void> group<T>(
      List<T> items,
      String Function(T) id,
      String Function(T) name,
      Future<Iterable<String>> Function() saved,
      Future<void> Function(T) create,
    ) async {
      if (items.every((x) => _done.contains(id(x)))) return;
      final there = again ? (await saved()).toList() : <String>[];
      for (final x in items) {
        if (_done.contains(id(x))) continue;
        if (!there.remove(name(x))) {
          try {
            await create(x);
          } on Object catch (e) {
            // No answer at all: the rest would only wait as long.
            if (e is DioException && e.response == null) rethrow;
            continue;
          }
        }
        _done.add(id(x));
      }
    }

    try {
      if (activeBills.isNotEmpty && _accounts.isEmpty) {
        _accounts = await _accountsByName();
      }
      final categories = activeBills.isEmpty
          ? const <String, String>{}
          : await _categories();
      await group(
        activeBills,
        (b) => b.id,
        (b) => b.name,
        () async => (await bills.list()).bills.map((b) => b.name),
        (b) {
          final leaf = _draft.leafOf(b)!;
          return bills.create(
            BillInput(
              kind: BillKind.expense,
              name: b.name,
              amountMinor: b.amountMinor,
              accountId: _accounts[leaf.id]!,
              cycle: BillCycle.monthly,
              anchorDate: firstDue(b.dueDay, DateTime.now()),
              currency: leaf.wallet.currency,
              categoryId: categories[guessBill(b.name)?.category],
            ),
          );
        },
      );
      await group(
        activeAssets,
        (a) => a.id,
        (a) => a.input.name,
        () async => (await wealth.list()).map((a) => a.name),
        (a) => wealth.create(a.input),
      );
      await group(
        activeCards,
        (c) => c.id,
        (c) => c.name,
        () async => (await cards.list()).map((c) => c.name),
        (c) => cards.create(
          name: c.name,
          number: c.number,
          format: c.format,
          color: c.color,
          category: c.category,
          note: c.note,
        ),
      );
    } on Object {
      // Counted below, whatever it was.
    }
    state = (unsaved: left(), sending: false);
  }

  /// The ids of the categories by code; without them the bills go without.
  Future<Map<String, String>> _categories() async {
    try {
      return {
        for (final c in await ref.read(moneyRepositoryProvider).categories())
          if (!c.income) c.code: c.id,
      };
    } on Object {
      return const {};
    }
  }

  /// The ids of the draft's places when the answer that named them was lost.
  Future<Map<String, String>> _accountsByName() async {
    final view = await ref.read(moneyRepositoryProvider).load();
    return {
      for (final leaf in _draft.leaves)
        for (final w in view.wallets)
          if (w.institutionName == leaf.wallet.institutionName &&
              w.name == leaf.wallet.name)
            if (leaf.pocket == null)
              leaf.id: w.id
            else
              for (final p in w.pockets)
                if (p.name == leaf.pocket!.name) leaf.id: p.key,
    };
  }
}

final setupExtrasProvider = NotifierProvider<SetupExtras, ExtrasState>(
  SetupExtras.new,
);
