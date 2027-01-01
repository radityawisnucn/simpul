import 'package:dio/dio.dart';
import 'package:flutter/painting.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api_error.dart';
import '../../money_view/money_view_provider.dart';
import '../data/cards_cache.dart';
import '../data/cards_repository.dart';
import '../domain/member_card.dart';

/// The cards in list order. [offline]: the server could not be reached and
/// these come from the copy on the device, so writes will fail.
class CardsState {
  const CardsState(this.cards, {this.offline = false});

  final List<MemberCard> cards;
  final bool offline;
}

/// No answer from the server at all, or a server fault: not a refusal.
bool _unreachable(Object e) =>
    e is DioException &&
    (e.response == null || (e.response!.statusCode ?? 0) >= 500);

/// The user's member cards, loaded from `GET /cards`; the last list stays on
/// the device. Every write goes to the repository first
/// and throws what it throws; the list changes only after it succeeded.
class CardsController extends AsyncNotifier<CardsState> {
  late CardsRepository _repo;

  /// Counts the loads: only the newest one may set the list or the copy.
  var _asked = 0;
  String? _user;

  @override
  Future<CardsState> build() async {
    _repo = ref.watch(apiCardsRepositoryProvider);
    _user = ref.watch(serverUserProvider);
    return _load();
  }

  Future<CardsState> _load() async {
    final user = _user;
    final asked = ++_asked;
    // Signed out or still in setup: nothing to ask the server for.
    if (user == null) return const CardsState([]);
    try {
      final cards = await _repo.list();
      if (asked == _asked) await _remember(user, cards);
      return CardsState(cards);
    } catch (e) {
      if (_unreachable(e)) {
        final copy = await _saved(user);
        if (copy != null) return CardsState(copy, offline: true);
      }
      rethrow;
    }
  }

  Future<List<MemberCard>?> _saved(String user) async {
    try {
      return await ref.read(cardsCacheProvider).read(user);
    } catch (_) {
      return null;
    }
  }

  // The copy is a courtesy: a store that fails must not fail the screen.
  // A list that lands after the user signed out must not be saved again.
  Future<void> _remember(String user, List<MemberCard> cards) async {
    if (ref.read(serverUserProvider) != user) return;
    try {
      await ref.read(cardsCacheProvider).write(user, cards);
    } catch (_) {}
  }

  List<MemberCard> get _cards => state.value?.cards ?? const [];

  Future<void> _set(List<MemberCard> cards) async {
    cards = [...cards]..sort(compareCards);
    state = AsyncData(CardsState(cards));
    if (_user case final user?) await _remember(user, cards);
  }

  /// Load again; the list on screen stays until the answer comes. Without one
  /// it is a first load again.
  Future<void> refresh() async {
    final before = state.value;
    if (before == null) state = const AsyncLoading();
    final load = _load();
    final asked = _asked;
    final next = await AsyncValue.guard(() => load);
    if (!ref.mounted || asked != _asked) return;
    final error = next.error;
    state = before != null && error != null && _unreachable(error)
        ? AsyncData(CardsState(before.cards, offline: true))
        : next;
  }

  Future<MemberCard> create({
    required String name,
    required String number,
    required CodeFormat format,
    required Color color,
    CardCategory category = CardCategory.other,
    String? note,
  }) async {
    final card = await _repo.create(
      name: name,
      number: number,
      format: format,
      color: color,
      category: category,
      note: note,
    );
    await _set([..._cards, card]);
    return card;
  }

  /// Sends the whole form; an empty [note] clears it.
  Future<void> edit(
    String id, {
    required String name,
    required String number,
    required CodeFormat format,
    required Color color,
    required CardCategory category,
    required String note,
  }) async {
    final card = await _repo.update(
      id,
      name: name,
      number: number,
      format: format,
      color: color,
      category: category,
      note: note,
    );
    await _set([for (final c in _cards) c.id == id ? card : c]);
  }

  Future<void> toggleFavorite(String id) async {
    final current = _cards.firstWhere((c) => c.id == id);
    final card = await _repo.update(id, favorite: !current.favorite);
    await _set([for (final c in _cards) c.id == id ? card : c]);
  }

  /// One place up ([delta] -1) or down (1) among the cards of the same
  /// favourite kind; a no-op at the edge.
  Future<void> move(String id, int delta) async {
    final cards = _cards;
    final i = cards.indexWhere((c) => c.id == id);
    final j = i + delta;
    if (i < 0 || j < 0 || j >= cards.length) return;
    if (cards[i].favorite != cards[j].favorite) return;
    await reorder(
      [for (final c in cards) c.id]
        ..[i] = cards[j].id
        ..[j] = id,
    );
  }

  /// The cards in the order of [ids]; the rest keep their places.
  // shortcut: the whole list is renumbered to its positions, one PATCH per card
  // whose number differs (at most 50), until the API takes a move.
  Future<void> reorder(List<String> ids) async {
    final moved = [
      for (final id in ids) ..._cards.where((c) => c.id == id),
    ].iterator;
    final next = [
      for (final c in _cards)
        if (ids.contains(c.id)) (moved..moveNext()).current else c,
    ];
    try {
      for (final (k, c) in next.indexed) {
        if (c.sortOrder != k) await _repo.update(c.id, sortOrder: k);
      }
    } catch (_) {
      // Some numbers may be saved already: show what the server has.
      await refresh();
      rethrow;
    }
    await _set([for (final (k, c) in next.indexed) c.copyWith(sortOrder: k)]);
  }

  /// A card another device already deleted is gone either way.
  Future<void> remove(String id) async {
    try {
      await _repo.delete(id);
    } catch (e) {
      if (problemCode(e) != 'NOT_FOUND') rethrow;
    }
    await _set([
      for (final c in _cards)
        if (c.id != id) c,
    ]);
  }
}

final cardsProvider = AsyncNotifierProvider<CardsController, CardsState>(
  CardsController.new,
  // The screen offers a retry; no silent retries behind it.
  retry: (_, _) => null,
);
