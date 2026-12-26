import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:simpul_api/simpul_api.dart';

import '../../money/data/money_repository.dart';
import '../../money_view/money_view_provider.dart';
import '../../report/domain/span.dart';

typedef HistoryState = ({
  List<JournalListItem> items,
  String? nextCursor,
  bool moreFailed,
});

/// Which journals: of one Wallet with its Pockets, of one server type, with
/// [search] in the note or the place, or under one of the categories [named]:
/// codes with commas between them, since a list is no key. Null and '' leave a
/// filter out.
typedef HistoryQuery = ({
  String? account,
  String? type,
  String search,
  String named,

  /// Null is every day.
  Span? span,
});

/// The journals a query finds, newest first, a page at a time.
class AccountHistory extends AsyncNotifier<HistoryState> {
  AccountHistory(this.query);

  final HistoryQuery query;
  var _busy = false;

  @override
  Future<HistoryState> build() async {
    // Reloads with the money: a journal just recorded moves the balances.
    final user = ref.watch(serverUserProvider);
    // Only new data, not the loading state in between: one refetch.
    if (user != null) {
      ref.watch(serverMoneyProvider(user).select((m) => m.value));
    }
    final page = await _ask(ref.read(moneyRepositoryProvider), query);
    return (items: page.items, nextCursor: page.nextCursor, moreFailed: false);
  }

  /// Appends the next page; a failure keeps the rows and flags it.
  Future<void> more() async {
    final s = state.value;
    if (_busy || s == null) return;
    _busy = true;
    state = AsyncData(
      await _nextPage(ref.read(moneyRepositoryProvider), query, s),
    );
    _busy = false;
  }
}

Future<HistoryPage> _ask(
  MoneyRepository repo,
  HistoryQuery q, [
  String? cursor,
]) => repo.accountHistory(
  q.account,
  cursor: cursor,
  from: q.span?.$1,
  to: q.span?.$2,
  type: q.type,
  search: q.search.isEmpty ? null : q.search,
  searchCategories: q.named.isEmpty ? null : q.named.split(','),
);

/// Every journal of [span], page after page.
Future<List<JournalListItem>> journalsIn(
  MoneyRepository repo,
  Span span, {
  String? account,
  List<String>? spentOn,
  List<String>? earnedOn,
}) async {
  final items = <JournalListItem>[];
  String? cursor;
  do {
    final page = await repo.accountHistory(
      account,
      from: span.$1,
      to: span.$2,
      spentOn: spentOn,
      earnedOn: earnedOn,
      limit: 100,
      cursor: cursor,
    );
    items.addAll(page.items);
    cursor = page.nextCursor;
  } while (cursor != null);
  return items;
}

/// [s] with the page after it; a failure keeps its rows and flags it.
Future<HistoryState> _nextPage(
  MoneyRepository repo,
  HistoryQuery query,
  HistoryState s,
) async {
  if (s.nextCursor == null) return s;
  try {
    final page = await _ask(repo, query, s.nextCursor);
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
    final next = await _nextPage(ref.read(moneyRepositoryProvider), (
      account: null,
      type: null,
      search: '',
      named: '',
      span: null,
    ), state);
    if (base != _base) return;
    state = next;
    _busy = false;
  }
}

final activityMoreProvider =
    NotifierProvider.autoDispose<ActivityMore, HistoryState>(ActivityMore.new);

final accountHistoryProvider = AsyncNotifierProvider.autoDispose
    .family<AccountHistory, HistoryState, HistoryQuery>(
      AccountHistory.new,
      // The screen offers a retry; no silent retries behind it.
      retry: (_, _) => null,
    );
