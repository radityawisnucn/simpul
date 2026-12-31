import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/painting.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/features/auth/data/auth_repository.dart';
import 'package:simpul/features/auth/presentation/session_controller.dart';
import 'package:simpul/features/cards/data/cards_cache.dart';
import 'package:simpul/features/cards/data/cards_repository.dart';
import 'package:simpul/features/cards/domain/member_card.dart';
import 'package:simpul/features/cards/presentation/cards_controller.dart';
import 'package:simpul/features/money_view/money_view_provider.dart';

import '../support/fake_auth_repository.dart';
import '../support/fake_cards_cache.dart';
import '../support/fake_cards_repository.dart';

MemberCard _card(
  String id, {
  bool favorite = false,
  int order = 0,
  String number = '123456',
}) => MemberCard(
  id: id,
  name: 'Card $id',
  number: number,
  format: CodeFormat.code128,
  color: const Color(0xFF3B3EC4),
  favorite: favorite,
  sortOrder: order,
);

DioException _offline() => DioException.connectionError(
  requestOptions: RequestOptions(path: '/cards'),
  reason: 'no network',
);

List<String> _ids(ProviderContainer c) => [
  for (final x in c.read(cardsProvider).requireValue.cards) x.id,
];

typedef _Setup = ({
  ProviderContainer container,
  FakeCardsRepository repo,
  FakeCardsCache cache,
});

Future<_Setup> _setup({
  List<MemberCard> remote = const [],
  FakeCardsCache? cache,
  bool onboarded = true,
  bool sample = false,
  FakeAuthRepository? auth,
}) async {
  final repo = FakeCardsRepository(remote);
  final store = cache ?? FakeCardsCache();
  final container = ProviderContainer(
    overrides: [
      authRepositoryProvider.overrideWithValue(
        auth ??
            (FakeAuthRepository()
              ..restored = fakeSession(isOnboarded: onboarded)),
      ),
      apiCardsRepositoryProvider.overrideWithValue(repo),
      cardsCacheProvider.overrideWithValue(store),
    ],
  );
  addTearDown(container.dispose);
  await container.read(sessionControllerProvider.future);
  if (sample) container.read(sampleDataProvider.notifier).use();
  return (container: container, repo: repo, cache: store);
}

void main() {
  group('server mode', () {
    test(
      'loads the list, favourites first, and keeps a copy for offline',
      () async {
        final s = await _setup(
          remote: [_card('a', order: 0), _card('b', order: 1, favorite: true)],
        );
        final state = await s.container.read(cardsProvider.future);

        expect([for (final c in state.cards) c.id], ['b', 'a']);
        expect(state.offline, isFalse);
        expect([for (final c in s.cache.cards!) c.id], ['b', 'a']);
      },
    );

    test(
      'an unreachable server shows the saved copy, marked offline',
      () async {
        final s = await _setup(remote: [_card('a')]);
        await s.container.read(cardsProvider.future);
        s.repo.failures['list'] = _offline();

        s.container.invalidate(cardsProvider);
        final state = await s.container.read(cardsProvider.future);

        expect(state.offline, isTrue);
        expect([for (final c in state.cards) c.id], ['a']);
      },
    );

    test('a server error (5xx) also falls back to the saved copy', () async {
      final s = await _setup(remote: [_card('a')]);
      await s.container.read(cardsProvider.future);
      s.repo.failures['list'] = problemError(503, 'UNAVAILABLE');

      s.container.invalidate(cardsProvider);

      expect((await s.container.read(cardsProvider.future)).offline, isTrue);
    });

    test(
      'with no saved copy the load is an error, and refresh retries',
      () async {
        final s = await _setup(remote: [_card('a')]);
        s.repo.failures['list'] = _offline();

        await expectLater(
          s.container.read(cardsProvider.future),
          throwsA(isA<DioException>()),
        );
        expect(s.container.read(cardsProvider).hasError, isTrue);

        s.repo.failures.remove('list');
        await s.container.read(cardsProvider.notifier).refresh();
        expect(_ids(s.container), ['a']);
        expect(s.container.read(cardsProvider).requireValue.offline, isFalse);
      },
    );

    test('a refresh that fails keeps the list and marks it offline', () async {
      final s = await _setup(remote: [_card('a')]);
      await s.container.read(cardsProvider.future);
      s.repo.failures['list'] = _offline();
      s.cache.cards = null;

      await s.container.read(cardsProvider.notifier).refresh();

      final state = s.container.read(cardsProvider).requireValue;
      expect([for (final c in state.cards) c.id], ['a']);
      expect(state.offline, isTrue);
    });

    test('a list that arrives after sign-out is not saved', () async {
      final s = await _setup(remote: [_card('a')]);
      s.repo.gate = Completer();
      s.container.read(cardsProvider.future).ignore();
      await Future<void>.delayed(Duration.zero);

      await s.container.read(sessionControllerProvider.notifier).logout();
      s.repo.gate!.complete();
      await Future<void>.delayed(const Duration(milliseconds: 20));

      expect(s.cache.cards, isNull);
    });

    test('a refused call (4xx) never shows the saved copy', () async {
      final s = await _setup(
        remote: [_card('a')],
        cache: FakeCardsCache(userId: 'x', cards: [_card('old')]),
      );
      s.repo.failures['list'] = problemError(403, 'ONBOARDING_REQUIRED');

      await expectLater(
        s.container.read(cardsProvider.future),
        throwsA(isA<DioException>()),
      );
    });

    test('a saved copy of another user is not shown', () async {
      final s = await _setup(
        cache: FakeCardsCache(userId: 'someone-else', cards: [_card('old')]),
      );
      s.repo.failures['list'] = _offline();

      await expectLater(
        s.container.read(cardsProvider.future),
        throwsA(isA<DioException>()),
      );
    });

    test('a store that cannot be reached does not break the list', () async {
      final s = await _setup(
        remote: [_card('a')],
        cache: FakeCardsCache(fails: true),
      );
      final state = await s.container.read(cardsProvider.future);
      expect([for (final c in state.cards) c.id], ['a']);
    });
  });

  group('writes', () {
    test('create goes below the favourites and into the saved copy', () async {
      final s = await _setup(remote: [_card('a', favorite: true)]);
      await s.container.read(cardsProvider.future);

      final created = await s.container
          .read(cardsProvider.notifier)
          .create(
            name: ' New ',
            number: '999',
            format: CodeFormat.code39,
            color: const Color(0xFF14160F),
            note: 'n',
          );

      expect(_ids(s.container), ['a', created.id]);
      expect([for (final c in s.cache.cards!) c.id], ['a', created.id]);
    });

    test('a refused create keeps the list and throws the problem', () async {
      final s = await _setup(remote: [_card('a')]);
      await s.container.read(cardsProvider.future);
      s.repo.failures['create'] = problemError(409, 'LIMIT_REACHED');

      await expectLater(
        s.container
            .read(cardsProvider.notifier)
            .create(
              name: 'x',
              number: '1',
              format: CodeFormat.code128,
              color: const Color(0xFF14160F),
            ),
        throwsA(isA<DioException>()),
      );
      expect(_ids(s.container), ['a']);
    });

    test('edit replaces the card and keeps its place', () async {
      final s = await _setup(remote: [_card('a'), _card('b', order: 1)]);
      await s.container.read(cardsProvider.future);

      await s.container
          .read(cardsProvider.notifier)
          .edit(
            'a',
            name: 'Renamed',
            number: '555',
            format: CodeFormat.code128,
            color: const Color(0xFF475569),
            category: CardCategory.sport,
            note: '',
          );

      final a = s.container.read(cardsProvider).requireValue.cards.first;
      expect((a.id, a.name, a.number, a.note), ('a', 'Renamed', '555', null));
      expect(a.category, CardCategory.sport);
    });

    test('toggleFavorite sends the flag and sorts favourites first', () async {
      final s = await _setup(remote: [_card('a'), _card('b', order: 1)]);
      await s.container.read(cardsProvider.future);

      await s.container.read(cardsProvider.notifier).toggleFavorite('b');
      expect(_ids(s.container), ['b', 'a']);
      expect(
        s.container.read(cardsProvider).requireValue.cards.first.favorite,
        isTrue,
      );

      await s.container.read(cardsProvider.notifier).toggleFavorite('b');
      expect(_ids(s.container), ['a', 'b']);
    });

    test(
      'move sends sortOrder only for the cards whose place changed',
      () async {
        final s = await _setup(
          remote: [_card('a'), _card('b', order: 1), _card('c', order: 2)],
        );
        await s.container.read(cardsProvider.future);
        s.repo.calls.clear();

        await s.container.read(cardsProvider.notifier).move('c', -1);

        expect(_ids(s.container), ['a', 'c', 'b']);
        expect(s.repo.calls, unorderedEquals(['update:b', 'update:c']));
        expect([for (final c in await s.repo.list()) c.id], ['a', 'c', 'b']);
      },
    );

    test(
      'move stops at the edge and between favourites and the rest',
      () async {
        final s = await _setup(
          remote: [_card('f', favorite: true), _card('a', order: 1)],
        );
        await s.container.read(cardsProvider.future);
        s.repo.calls.clear();
        final notifier = s.container.read(cardsProvider.notifier);

        await notifier.move('f', -1);
        await notifier.move('f', 1);
        await notifier.move('a', -1);
        await notifier.move('a', 1);

        expect(s.repo.calls, isEmpty);
      },
    );

    test('a failed move reloads the order from the server', () async {
      final s = await _setup(
        remote: [_card('a'), _card('b', order: 1), _card('c', order: 2)],
      );
      await s.container.read(cardsProvider.future);
      s.repo.failures['update:c'] = _offline();

      await expectLater(
        s.container.read(cardsProvider.notifier).move('c', -1),
        throwsA(isA<DioException>()),
      );

      expect(_ids(s.container), [for (final c in await s.repo.list()) c.id]);
    });

    test('remove deletes and drops the card from the copy', () async {
      final s = await _setup(remote: [_card('a'), _card('b', order: 1)]);
      await s.container.read(cardsProvider.future);

      await s.container.read(cardsProvider.notifier).remove('a');

      expect(_ids(s.container), ['b']);
      expect([for (final c in s.cache.cards!) c.id], ['b']);
    });

    test(
      'removing a card another device already deleted is not an error',
      () async {
        final s = await _setup(remote: [_card('a')]);
        await s.container.read(cardsProvider.future);
        s.repo.failures['delete:a'] = problemError(404, 'NOT_FOUND');

        await s.container.read(cardsProvider.notifier).remove('a');

        expect(_ids(s.container), isEmpty);
      },
    );

    test('a failed remove keeps the card', () async {
      final s = await _setup(remote: [_card('a')]);
      await s.container.read(cardsProvider.future);
      s.repo.failures['delete:a'] = _offline();

      await expectLater(
        s.container.read(cardsProvider.notifier).remove('a'),
        throwsA(isA<DioException>()),
      );
      expect(_ids(s.container), ['a']);
    });
  });

  group('local mode', () {
    test(
      'a demo on sample data has five cards and never calls the server',
      () async {
        final s = await _setup(sample: true);
        final state = await s.container.read(cardsProvider.future);

        expect(
          [for (final c in state.cards) c.name],
          ['Alfamart', 'Indomaret', 'Toko Buku', 'Gym', 'Kopi Tetangga'],
        );
        for (final c in state.cards) {
          expect(validateCardNumber(c.number, c.format), isNull);
        }
        await s.container
            .read(cardsProvider.notifier)
            .create(
              name: 'x',
              number: '1',
              format: CodeFormat.code128,
              color: const Color(0xFF14160F),
            );
        expect(s.repo.calls, isEmpty);
        expect(s.cache.cards, isNull);
      },
    );

    test('a user not onboarded on the server starts empty', () async {
      final s = await _setup(onboarded: false);
      final state = await s.container.read(cardsProvider.future);
      expect(state.cards, isEmpty);
      expect(s.repo.calls, isEmpty);
    });

    test('the 51st card is refused with LIMIT_REACHED (BR-41)', () async {
      final s = await _setup(sample: true);
      final notifier = s.container.read(cardsProvider.notifier);
      await s.container.read(cardsProvider.future);
      Future<void> add() => notifier.create(
        name: 'x',
        number: '1',
        format: CodeFormat.code128,
        color: const Color(0xFF14160F),
      );
      for (var i = 5; i < maxCards; i++) {
        await add();
      }
      await expectLater(
        add(),
        throwsA(
          isA<DioException>().having(
            (e) => e.response?.data,
            'problem',
            containsPair('code', 'LIMIT_REACHED'),
          ),
        ),
      );
    });
  });

  test('an answer that comes late does not replace a newer one', () async {
    final s = await _setup(remote: [_card('a')]);
    await s.container.read(cardsProvider.future);
    final cards = s.container.read(cardsProvider.notifier);
    final slow = s.repo.gate = Completer<void>();
    final first = cards.refresh();
    s.repo.gate = null;
    await cards.refresh();
    s.repo.failures['list'] = _offline();
    slow.complete();
    await first;
    expect(s.container.read(cardsProvider).requireValue.offline, isFalse);
  });

  test('logging out wipes the saved copy', () async {
    final s = await _setup(
      remote: [_card('a')],
      cache: FakeCardsCache(userId: 'u', cards: [_card('a')]),
    );
    await s.container.read(sessionControllerProvider.notifier).logout();
    await Future<void>.delayed(Duration.zero);
    expect(s.cache.cleared, 1);
  });

  test('another user starts with nothing of the previous one', () async {
    final s = await _setup(remote: [_card('a')]);
    await s.container.read(cardsProvider.future);
    await s.container.read(sessionControllerProvider.notifier).logout();
    final state = await s.container.read(cardsProvider.future);
    expect(state.cards, isEmpty);
  });
}
