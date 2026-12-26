import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:simpul/core/api_client.dart';
import 'package:simpul/core/api_error.dart';
import 'package:simpul/core/platform_capabilities.dart';
import 'package:simpul/features/auth/data/token_store.dart';
import 'package:simpul/features/auth/presentation/session_controller.dart';
import 'package:simpul_api/simpul_api.dart';

import 'support/fake_api.dart';

/// A signed-in Android container: restore ran once and handed out access 'a1'.
Future<(ProviderContainer, FakeAdapter, MemoryTokenStore)> _signedIn() async {
  final store = MemoryTokenStore('r1');
  final container = ProviderContainer(
    overrides: [
      platformCapabilitiesProvider.overrideWithValue(
        const AndroidCapabilities(),
      ),
      tokenStoreProvider.overrideWithValue(store),
    ],
  );
  addTearDown(container.dispose);
  final adapter = FakeAdapter(
    (_) async => FakeReply(200, sessionJson('a1', refresh: 'r2')),
  );
  container.read(simpulApiProvider).dio.httpClientAdapter = adapter;
  await container.read(sessionControllerProvider.future);
  adapter.requests.clear();
  return (container, adapter, store);
}

AuthApi _auth(ProviderContainer c) => c.read(simpulApiProvider).getAuthApi();

void main() {
  test(
    'two parallel 401s trigger one refresh and both retry with the new token',
    () async {
      final (container, adapter, _) = await _signedIn();
      adapter.reply = (r) async {
        if (r.path == '/auth/refresh') {
          await Future<void>.delayed(const Duration(milliseconds: 10));
          return FakeReply(200, sessionJson('a2', refresh: 'r3'));
        }
        return r.headers['Authorization'] == 'Bearer a2'
            ? FakeReply(200, meJson())
            : FakeReply.problem(401, 'UNAUTHENTICATED');
      };

      final results = await Future.wait([
        _auth(container).getAuthMe(xClient: 'android'),
        _auth(container).getAuthMe(xClient: 'android'),
      ]);

      expect(results.map((r) => r.statusCode), [200, 200]);
      expect(adapter.to('/auth/refresh'), hasLength(1));
      final retried = adapter
          .to('/auth/me')
          .where((r) => r.headers['Authorization'] == 'Bearer a2');
      expect(retried, hasLength(2));
    },
  );

  test('a request is not sent again as another user', () async {
    // On the web the tabs share one cookie: a refresh can answer with the
    // Space another tab switched to.
    final (container, adapter, _) = await _signedIn();
    adapter.reply = (r) async => r.path == '/auth/refresh'
        ? FakeReply(200, {
            ...sessionJson('a2', refresh: 'r3'),
            'user': {...meJson(), 'id': '018f0000-0000-7000-8000-0000000000ff'},
          })
        : FakeReply.problem(401, 'UNAUTHENTICATED');

    await expectLater(
      _auth(
        container,
      ).createSpace(spaceCreate: SpaceCreate((b) => b..name = 'Usaha')),
      throwsA(isA<DioException>()),
    );
    expect(adapter.to('/spaces'), hasLength(1));
  });

  test('a switch with a dead refresh token fails instead of waiting on '
      'itself', () async {
    final (container, adapter, _) = await _signedIn();
    adapter.reply = (r) async => FakeReply.problem(401, 'UNAUTHENTICATED');

    await expectLater(
      container
          .read(sessionControllerProvider.notifier)
          .switchSpace('s1')
          .timeout(const Duration(seconds: 2)),
      throwsA(isA<DioException>()),
    );
    expect(adapter.to('/auth/refresh'), isEmpty);
  });

  test('refresh failure leaves the error and signs out', () async {
    final (container, adapter, store) = await _signedIn();
    adapter.reply = (r) async => FakeReply.problem(401, 'UNAUTHENTICATED');

    final error = await _auth(container)
        .getAuthMe(xClient: 'android')
        .then<Object?>((_) => null, onError: (e) => e);

    expect(error, isA<DioException>());
    expect(problemCode(error!), 'UNAUTHENTICATED');
    expect(adapter.to('/auth/refresh'), hasLength(1));
    expect(adapter.to('/auth/me'), hasLength(1));
    expect(container.read(sessionControllerProvider).value, isNull);
    expect(store.token, isNull);
  });

  test(
    'a refresh connection error keeps the session and the stored token',
    () async {
      final (container, adapter, store) = await _signedIn();
      adapter.reply = (r) async {
        if (r.path == '/auth/refresh') {
          throw DioException.connectionError(requestOptions: r, reason: 'down');
        }
        return FakeReply.problem(401, 'UNAUTHENTICATED');
      };

      final error = await _auth(container)
          .getAuthMe(xClient: 'android')
          .then<Object?>((_) => null, onError: (e) => e);

      expect(problemCode(error!), 'UNAUTHENTICATED');
      expect(adapter.to('/auth/refresh'), hasLength(1));
      expect(container.read(sessionControllerProvider).value, isNotNull);
      expect(store.token, 'r2');
    },
  );

  test('401 from /auth/login is not intercepted', () async {
    final (container, adapter, _) = await _signedIn();
    adapter.reply = (r) async => FakeReply.problem(401, 'UNAUTHENTICATED');

    final call = _auth(container).postAuthLogin(
      xClient: 'android',
      loginRequest: LoginRequest(
        (b) => b
          ..email = 'a@example.com'
          ..password = 'wrong password',
      ),
    );

    await expectLater(call, throwsA(isA<DioException>()));
    expect(adapter.to('/auth/refresh'), isEmpty);
    expect(container.read(sessionControllerProvider).value, isNotNull);
  });

  test('requests carry the access token as a bearer header', () async {
    final (container, adapter, _) = await _signedIn();
    adapter.reply = (r) async => FakeReply(200, meJson());

    await _auth(container).getAuthMe(xClient: 'android');

    expect(adapter.requests.single.headers['Authorization'], 'Bearer a1');
  });
}
