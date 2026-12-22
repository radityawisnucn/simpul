import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:simpul_api/simpul_api.dart';

import '../../money/data/money_repository.dart';
import '../../money_view/money_view_provider.dart';

typedef HistoryState = ({
  List<JournalListItem> items,
  String? nextCursor,
  bool moreFailed,
});

/// One Wallet's journals, newest first, a page at a time.
class AccountHistory extends AsyncNotifier<HistoryState> {
  AccountHistory(this.accountId);

  final String accountId;
  var _busy = false;

  @override
  Future<HistoryState> build() async {
    // Reloads with the money: a journal just recorded moves the balances.
    final user = ref.watch(serverUserProvider);
    // Only new data, not the loading state in between: one refetch.
    if (user != null) {
      ref.watch(serverMoneyProvider(user).select((m) => m.value));
    }
    final page = await ref
        .read(moneyRepositoryProvider)
        .accountHistory(accountId);
    return (items: page.items, nextCursor: page.nextCursor, moreFailed: false);
  }

  /// Appends the next page; a failure keeps the rows and flags it.
  Future<void> more() async {
    final s = state.value;
    if (_busy || s == null) return;
    _busy = true;
    state = AsyncData(
      await _nextPage(ref.read(moneyRepositoryProvider), accountId, s),
    );
    _busy = false;
  }
}

/// [s] with the page after it; a failure keeps its rows and flags it.
Future<HistoryState> _nextPage(
  MoneyRepository repo,
  String? accountId,
  HistoryState s,
) async {
  if (s.nextCursor == null) return s;
  try {
    final page = await repo.accountHistory(accountId, cursor: s.nextCursor);
    return (
      items: [...s.items, ...page.items],
      nextCursor: page.nextCursor,
      moreFailed: false,
    );
  } catch (_) {
    return (items: s.items, nextCursor: s.nextCursor, moreFailed: true);
  }
}

/// The journals of every Wallet older than the first page [MoneyView]
/// holds. Starts over when the money reloads, so no row shows twice.
class ActivityMore extends Notifier<HistoryState> {
  var _busy = false;

  /// Counts the rebuilds: a page asked before one belongs to a first page
  /// that is gone.
  var _base = 0;

  @override
  HistoryState build() {
    _base++;
    _busy = false;
    return (
      items: const [],
      nextCursor: ref.watch(moneyViewProvider).activityCursor,
      moreFailed: false,
    );
  }

  Future<void> more() async {
    if (_busy) return;
    _busy = true;
    final base = _base;
    final next = await _nextPage(
      ref.read(moneyRepositoryProvider),
      null,
      state,
    );
    if (base != _base) return;
    state = next;
    _busy = false;
  }
}

final activityMoreProvider =
    NotifierProvider.autoDispose<ActivityMore, HistoryState>(ActivityMore.new);

final accountHistoryProvider = AsyncNotifierProvider.autoDispose
    .family<AccountHistory, HistoryState, String>(
      AccountHistory.new,
      // The screen offers a retry; no silent retries behind it.
      retry: (_, _) => null,
    );
