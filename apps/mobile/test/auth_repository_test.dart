import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/core/platform_capabilities.dart';
import 'package:simpul/features/auth/data/auth_repository.dart';
import 'package:simpul/features/auth/data/token_store.dart';
import 'package:simpul_api/simpul_api.dart';

import 'support/fake_api.dart';

(ApiAuthRepository, FakeAdapter, AccessTokenHolder) _repo(
  TokenStore store, {
  PlatformCapabilities platform = const AndroidCapabilities(),
}) {
  final api = SimpulApi(basePathOverride: 'http://api.test', interceptors: []);
  final adapter = FakeAdapter(
    (_) async => FakeReply(200, sessionJson('a2', refresh: 'r2')),
  );
  api.dio.httpClientAdapter = adapter;
  final token = AccessTokenHolder();
  return (ApiAuthRepository(api, platform, store, token), adapter, token);
}

void main() {
  test('restore returns null when the store is empty on android', () async {
    final (repo, adapter, _) = _repo(MemoryTokenStore());

    expect(await repo.restore(), isNull);
    expect(adapter.requests, isEmpty);
  });

  test('stores the new refresh token after restore', () async {
    final store = MemoryTokenStore('r1');
    final (repo, adapter, token) = _repo(store);

    final session = await repo.restore();

    expect(session?.accessToken, 'a2');
    expect(token.value, 'a2');
    expect(store.token, 'r2');
    final sent = adapter.requests.single;
    expect(sent.path, '/auth/refresh');
    expect(sent.headers['X-Client'], 'android');
    expect(sent.data.toString(), contains('r1'));
  });

  test('restore returns null and clears the store on 401', () async {
    final store = MemoryTokenStore('r1');
    final (repo, adapter, _) = _repo(store);
    adapter.reply = (_) async => FakeReply.problem(401, 'REFRESH_REUSED');

    expect(await repo.restore(), isNull);
    expect(store.token, isNull);
  });

  test(
    'restore on web calls refresh without a body and stores nothing',
    () async {
      final (repo, adapter, token) = _repo(
        const CookieTokenStore(),
        platform: const WebCapabilities(),
      );
      adapter.reply = (_) async => FakeReply(200, sessionJson('a2'));

      final session = await repo.restore();

      expect(session?.accessToken, 'a2');
      expect(token.value, 'a2');
      expect(adapter.requests.single.headers['X-Client'], 'web');
      expect(adapter.requests.single.data, isNull);
    },
  );

  test('logout clears the store even when the API call fails', () async {
    final store = MemoryTokenStore('r1');
    final (repo, adapter, token) = _repo(store);
    token.value = 'a1';
    adapter.reply = (r) async => throw DioException.connectionError(
      requestOptions: r,
      reason: 'refused',
    );

    await repo.logout();

    expect(store.token, isNull);
    expect(token.value, isNull);
  });

  test(
    'login keeps the access token in memory and the refresh token in the store',
    () async {
      final store = MemoryTokenStore();
      final (repo, _, token) = _repo(store);

      final session = await repo.login(
        email: 'a@example.com',
        password: 'secret',
      );

      expect(session.user.displayName, 'Demo');
      expect(token.value, 'a2');
      expect(store.token, 'r2');
    },
  );

  test('signInWithGoogle posts the id token and keeps the session', () async {
    final store = MemoryTokenStore();
    final (repo, adapter, token) = _repo(store);

    final session = await repo.signInWithGoogle('g1');

    expect(session.accessToken, 'a2');
    expect(token.value, 'a2');
    expect(store.token, 'r2');
    final sent = adapter.requests.single;
    expect(sent.path, '/auth/google');
    expect(sent.headers['X-Client'], 'android');
    expect(sent.data.toString(), contains('g1'));
  });

  test('setPassword without current sends only newPassword', () async {
    final (repo, adapter, _) = _repo(MemoryTokenStore());
    adapter.reply = (_) async => FakeReply(204);

    await repo.setPassword(newPassword: 'correct horse battery');

    final sent = adapter.requests.single;
    expect(sent.path, '/auth/password/change');
    expect(sent.data.toString(), contains('correct horse battery'));
    expect(sent.data.toString(), isNot(contains('currentPassword')));
  });

  test('requestReset posts the email', () async {
    final (repo, adapter, _) = _repo(MemoryTokenStore());
    adapter.reply = (_) async => FakeReply(202);

    await repo.requestReset('a@example.com');

    final sent = adapter.requests.single;
    expect(sent.path, '/auth/password/forgot');
    expect(sent.data.toString(), contains('a@example.com'));
  });

  test('resetPassword posts email, code and new password', () async {
    final (repo, adapter, _) = _repo(MemoryTokenStore());
    adapter.reply = (_) async => FakeReply(204);

    await repo.resetPassword(
      email: 'a@example.com',
      code: '012345',
      newPassword: 'correct horse battery',
    );

    final sent = adapter.requests.single;
    expect(sent.path, '/auth/password/reset');
    expect(sent.data.toString(), contains('012345'));
    expect(sent.data.toString(), contains('correct horse battery'));
  });

  test('deleteAccount clears the tokens without calling logout', () async {
    final store = MemoryTokenStore('r1');
    final (repo, adapter, token) = _repo(store);
    token.value = 'a1';
    adapter.reply = (_) async => FakeReply(204);

    await repo.deleteAccount(password: 'correct horse battery');

    final sent = adapter.requests.single;
    expect(sent.path, '/me');
    expect(sent.method, 'DELETE');
    expect(sent.headers['X-Client'], 'android');
    expect(sent.data.toString(), contains('correct horse battery'));
    expect(store.token, isNull);
    expect(token.value, isNull);
  });

  test('a failed deleteAccount keeps the tokens', () async {
    final store = MemoryTokenStore('r1');
    final (repo, adapter, token) = _repo(store);
    token.value = 'a1';
    adapter.reply = (_) async => FakeReply.problem(401, 'INVALID_CREDENTIALS');

    await expectLater(
      repo.deleteAccount(password: 'wrong'),
      throwsA(isA<DioException>()),
    );
    expect(store.token, 'r1');
    expect(token.value, 'a1');
  });
}
