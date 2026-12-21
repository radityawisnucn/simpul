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
    if (_busy || s == null || s.nextCursor == null) return;
    _busy = true;
    try {
      final page = await ref
          .read(moneyRepositoryProvider)
          .accountHistory(accountId, cursor: s.nextCursor);
      state = AsyncData((
        items: [...s.items, ...page.items],
        nextCursor: page.nextCursor,
        moreFailed: false,
      ));
    } catch (_) {
      state = AsyncData((
        items: s.items,
        nextCursor: s.nextCursor,
        moreFailed: true,
      ));
    } finally {
      _busy = false;
    }
  }
}

final accountHistoryProvider = AsyncNotifierProvider.autoDispose
    .family<AccountHistory, HistoryState, String>(
      AccountHistory.new,
      // The screen offers a retry; no silent retries behind it.
      retry: (_, _) => null,
    );
