import 'package:simpul/features/auth/data/auth_repository.dart';
import 'package:simpul_api/simpul_api.dart';

import 'fake_api.dart';

Me fakeMe({String displayName = 'Demo'}) => standardSerializers.deserializeWith(
  Me.serializer,
  meJson(displayName: displayName),
)!;

AuthSession fakeSession({String displayName = 'Demo'}) => AuthSession(
  accessToken: 'a',
  user: fakeMe(displayName: displayName),
);

/// Signed out at start; only the demo call is scripted.
class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository(this.demo);

  final Future<AuthSession> Function() demo;
  int demoCalls = 0;

  @override
  Future<AuthSession> startDemo() {
    demoCalls++;
    return demo();
  }

  @override
  Future<AuthSession?> restore() async => null;

  @override
  Future<void> logout() async {}

  @override
  Future<AuthSession> login({
    required String email,
    required String password,
  }) => throw UnimplementedError();

  @override
  Future<AuthSession> register({
    required String email,
    required String password,
    required String displayName,
  }) => throw UnimplementedError();
}
