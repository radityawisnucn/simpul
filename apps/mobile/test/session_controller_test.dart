import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/features/auth/data/auth_repository.dart';
import 'package:simpul/features/auth/presentation/session_controller.dart';
import 'package:simpul/features/cards/data/cards_cache.dart';
import 'package:simpul_api/simpul_api.dart';

import 'support/fake_auth_repository.dart';
import 'support/fake_cards_cache.dart';

Me _me() => fakeMe();

class _FakeRepo implements AuthRepository {
  int restores = 0;
  Completer<AuthSession?> next = Completer()..complete(null);
  int logouts = 0;

  @override
  Future<AuthSession?> restore() {
    restores++;
    return next.future;
  }

  Object? logoutError;

  @override
  Future<List<Space>> spaces() => throw UnimplementedError();

  @override
  Future<Space> createSpace(String name) => throw UnimplementedError();

  @override
  Future<Space> createSampleSpace({required String idempotencyKey}) =>
      throw UnimplementedError();

  @override
  Future<void> deleteSpace(String id) => throw UnimplementedError();

  Completer<AuthSession> switched = Completer();

  @override
  Future<AuthSession> switchSpace(String id) => switched.future;

  @override
  Future<void> logout() async {
    logouts++;
    if (logoutError != null) throw logoutError!;
  }

  @override
  Future<AuthSession> login({
    required String email,
    required String password,
    bool keepDemo = false,
  }) => throw UnimplementedError();

  @override
  Future<AuthSession> register({
    required String email,
    required String password,
    required String displayName,
    bool keepDemo = false,
  }) => throw UnimplementedError();

  @override
  Future<AuthSession> startDemo() => throw UnimplementedError();

  @override
  Future<AuthSession> signInWithGoogle(
    String idToken, {
    bool keepDemo = false,
  }) => throw UnimplementedError();

  @override
  Future<void> setPassword({String? current, required String newPassword}) =>
      throw UnimplementedError();

  @override
  Future<void> requestReset(String email) => throw UnimplementedError();

  @override
  Future<void> resetPassword({
    required String email,
    required String code,
    required String newPassword,
  }) => throw UnimplementedError();

  @override
  Future<void> deleteAccount({String? password, String? googleIdToken}) =>
      throw UnimplementedError();
}

ProviderContainer _container(_FakeRepo repo, [FakeCardsCache? cards]) {
  final c = ProviderContainer(
    overrides: [
      authRepositoryProvider.overrideWithValue(repo),
      cardsCacheProvider.overrideWithValue(cards ?? FakeCardsCache()),
    ],
  );
  addTearDown(c.dispose);
  return c;
}

void main() {
  _sessionWaitsForTheWipe();
  test('build restores the session and is signed out without one', () async {
    final repo = _FakeRepo();
    final c = _container(repo);

    expect(await c.read(sessionControllerProvider.future), isNull);
    expect(repo.restores, 1);
  });

  test('refreshAccess is single-flight', () async {
    final repo = _FakeRepo();
    final c = _container(repo);
    await c.read(sessionControllerProvider.future);
    repo.next = Completer();
    final controller = c.read(sessionControllerProvider.notifier);

    final first = controller.refreshAccess();
    final second = controller.refreshAccess();
    repo.next.complete(AuthSession(accessToken: 'a', user: _me()));

    expect(await Future.wait([first, second]), [true, true]);
    expect(repo.restores, 2);
    expect(c.read(sessionControllerProvider).value?.displayName, 'Demo');
  });

  test('a failed refresh signs out', () async {
    final repo = _FakeRepo();
    final c = _container(repo);
    final controller = c.read(sessionControllerProvider.notifier);
    await controller.signedIn(AuthSession(accessToken: 'a', user: _me()));
    expect(c.read(sessionControllerProvider).value, isNotNull);

    expect(await controller.refreshAccess(), isFalse);
    expect(c.read(sessionControllerProvider).value, isNull);
  });

  test('logout clears the session', () async {
    final repo = _FakeRepo();
    final c = _container(repo);
    final controller = c.read(sessionControllerProvider.notifier);
    await controller.signedIn(AuthSession(accessToken: 'a', user: _me()));

    await controller.logout();

    expect(repo.logouts, 1);
    expect(c.read(sessionControllerProvider).value, isNull);
  });

  test('a transient refresh failure keeps the session', () async {
    final repo = _FakeRepo();
    final c = _container(repo);
    final controller = c.read(sessionControllerProvider.notifier);
    await controller.signedIn(AuthSession(accessToken: 'a', user: _me()));
    repo.next = Completer()
      ..completeError(
        DioException.connectionError(
          requestOptions: RequestOptions(path: '/auth/refresh'),
          reason: 'down',
        ),
      );

    expect(await controller.refreshAccess(), isFalse);
    expect(c.read(sessionControllerProvider).value, isNotNull);
  });

  test('logout signs out even when the repository throws', () async {
    final repo = _FakeRepo()..logoutError = StateError('boom');
    final c = _container(repo);
    final controller = c.read(sessionControllerProvider.notifier);
    await controller.signedIn(AuthSession(accessToken: 'a', user: _me()));

    await expectLater(controller.logout(), throwsStateError);

    expect(c.read(sessionControllerProvider).value, isNull);
  });

  test('logout and account deletion wipe the card copy', () async {
    final cards = FakeCardsCache(userId: 'u1', cards: const []);
    final c = _container(_FakeRepo(), cards);
    final controller = c.read(sessionControllerProvider.notifier);
    await controller.signedIn(AuthSession(accessToken: 'a', user: _me()));

    await controller.logout();
    expect(cards.cleared, 1);

    await controller.signedIn(AuthSession(accessToken: 'a', user: _me()));
    await controller.accountDeleted();
    expect(cards.cleared, 2);
  });

  test('a card store that fails does not stop the sign-out', () async {
    final cards = _FailingClear();
    final c = _container(_FakeRepo(), cards);
    final controller = c.read(sessionControllerProvider.notifier);
    await controller.signedIn(AuthSession(accessToken: 'a', user: _me()));

    await controller.logout();

    expect(c.read(sessionControllerProvider).value, isNull);
  });
}

class _FailingClear extends FakeCardsCache {
  @override
  Future<void> clear() async => throw StateError('idb');
}

class _GatedClear extends FakeCardsCache {
  final gate = Completer<void>();

  @override
  Future<void> clear() => gate.future;
}

void _sessionWaitsForTheWipe() {
  testWidgets('a wipe that never ends does not hold the sign-out', (
    tester,
  ) async {
    final c = _container(_FakeRepo(), _GatedClear());
    final controller = c.read(sessionControllerProvider.notifier);
    await controller.signedIn(AuthSession(accessToken: 'a', user: _me()));

    var finished = false;
    controller.logout().then((_) => finished = true);
    await tester.pump(const Duration(seconds: 2));
    expect(finished, isFalse);
    await tester.pump(const Duration(seconds: 2));

    expect(finished, isTrue);
    expect(c.read(sessionControllerProvider).value, isNull);
  });

  test('logout and account deletion wait for the card wipe', () async {
    for (final deleteAccount in [false, true]) {
      final cards = _GatedClear();
      final c = _container(_FakeRepo(), cards);
      final controller = c.read(sessionControllerProvider.notifier);
      await controller.signedIn(AuthSession(accessToken: 'a', user: _me()));

      var finished = false;
      (deleteAccount ? controller.accountDeleted() : controller.logout()).then(
        (_) => finished = true,
      );
      await pumpEventQueue();
      expect(finished, isFalse, reason: 'deleteAccount=$deleteAccount');

      cards.gate.complete();
      await pumpEventQueue();
      expect(finished, isTrue);
      expect(c.read(sessionControllerProvider).value, isNull);
    }
  });
}
