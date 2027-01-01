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

/// Journals per page while scrolling: about two screens of them.
const historyPage = 25;

/// A page takes at least this long, so what says it is loading comes and goes
/// calmly instead of flashing by (ADR-0075).
const historyPageTime = Duration(milliseconds: 700);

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

  /// How many rows were on screen: a reload brings as many back, so the list
  /// does not shrink under the reader.
  var _count = 0;

  /// Counts the rebuilds: a page asked before one belongs to rows that are
  /// gone.
  var _base = 0;

  @override
  Future<HistoryState> build() async {
    _base++;
    _busy = false;
    // Reloads with the money: a journal just recorded moves the balances.
    final user = ref.watch(serverUserProvider);
    // Only new data, not the loading state in between: one refetch.
    if (user != null) {
      ref.watch(serverMoneyProvider(user).select((m) => m.value));
    }
    final repo = ref.read(moneyRepositoryProvider);
    final page = await _ask(repo, query);
    return _upTo(_count, repo, query, (
      items: page.items,
      nextCursor: page.nextCursor,
      moreFailed: false,
    ));
  }

  /// Appends the next page; a failure keeps the rows and flags it.
  Future<void> more() async {
    final s = state.value;
    if (_busy || s == null || state.isLoading) return;
    _busy = true;
    final base = _base;
    if (s.moreFailed) state = AsyncData(_retrying(s));
    final (next, _) = await (
      _nextPage(ref.read(moneyRepositoryProvider), query, s),
      Future<void>.delayed(historyPageTime),
    ).wait;
    // Left, or reloaded meanwhile: the rows this page belongs to are gone.
    if (!ref.mounted || base != _base) return;
    _busy = false;
    _count = next.items.length;
    state = AsyncData(next);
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
  limit: historyPage,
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

HistoryState _retrying(HistoryState s) =>
    (items: s.items, nextCursor: s.nextCursor, moreFailed: false);

/// [s] and the pages after it until it holds [count] rows.
Future<HistoryState> _upTo(
  int count,
  MoneyRepository repo,
  HistoryQuery query,
  HistoryState s,
) async {
  var all = s;
  while (all.items.length < count && all.nextCursor != null) {
    all = await _nextPage(repo, query, all);
    if (all.moreFailed) break;
  }
  return all;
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
    final here = {for (final j in s.items) j.id};
    return (
      items: [
        ...s.items,
        for (final j in page.items)
          if (!here.contains(j.id)) j,
      ],
      nextCursor: page.nextCursor,
      moreFailed: false,
    );
  } catch (_) {
    return (items: s.items, nextCursor: s.nextCursor, moreFailed: true);
  }
}

final accountHistoryProvider = AsyncNotifierProvider.autoDispose
    .family<AccountHistory, HistoryState, HistoryQuery>(
      AccountHistory.new,
      // The screen offers a retry; no silent retries behind it.
      retry: (_, _) => null,
    );
