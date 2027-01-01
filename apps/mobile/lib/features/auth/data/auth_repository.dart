import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:simpul_api/simpul_api.dart';

import '../../../core/api_client.dart';
import '../../../core/platform_capabilities.dart';
import 'token_store.dart';

class AuthSession {
  const AuthSession({required this.accessToken, required this.user});

  final String accessToken;
  final Me user;
}

/// [register], [login] and [signInWithGoogle] with `keepDemo` take what the demo
/// session on this device holds along to the account (ADR-0072). When they
/// fail nothing has changed and the demo goes on.
abstract interface class AuthRepository {
  Future<AuthSession> register({
    required String email,
    required String password,
    required String displayName,
    bool keepDemo = false,
  });
  Future<AuthSession> login({
    required String email,
    required String password,
    bool keepDemo = false,
  });
  Future<AuthSession> startDemo();
  Future<AuthSession> signInWithGoogle(String idToken, {bool keepDemo = false});

  /// Sets a first password (Google-only users) or changes it with [current].
  Future<void> setPassword({String? current, required String newPassword});

  /// Asks for a reset code; the API answers the same for unknown emails.
  Future<void> requestReset(String email);
  Future<void> resetPassword({
    required String email,
    required String code,
    required String newPassword,
  });

  /// Deletes the account, then clears the tokens locally: there is no
  /// session left to log out of.
  Future<void> deleteAccount({String? password, String? googleIdToken});

  /// The Spaces of this login, the main one first (ADR-0030).
  Future<List<Space>> spaces();
  Future<Space> createSpace(String name);

  /// The Space with sample data, made if there is none (ADR-0061).
  Future<Space> createSampleSpace({required String idempotencyKey});

  /// Removes the sample Space [id]; the server refuses any other.
  Future<void> deleteSpace(String id);

  /// Trades this session for one in the Space [id].
  Future<AuthSession> switchSpace(String id);

  /// Refreshes with the stored token (Android) or the cookie (web).
  /// Null when there is no token or the API rejects it with 401.
  Future<AuthSession?> restore();

  /// Clears the store and the access token even if the call fails.
  Future<void> logout();
}

class ApiAuthRepository implements AuthRepository {
  ApiAuthRepository(this._api, this._platform, this._store, this._token);

  final SimpulApi _api;
  final PlatformCapabilities _platform;
  final TokenStore _store;
  final AccessTokenHolder _token;

  String get _xClient => xClientFor(_platform);
  AuthApi get _auth => _api.getAuthApi();

  @override
  Future<AuthSession> register({
    required String email,
    required String password,
    required String displayName,
    bool keepDemo = false,
  }) async {
    final response = await _auth.postAuthRegister(
      xClient: _xClient,
      registerRequest: RegisterRequest(
        (b) => b
          ..email = email
          ..password = password
          ..displayName = displayName
          ..demoToken = keepDemo ? _token.value : null,
      ),
    );
    return _keep(response.data!);
  }

  @override
  Future<AuthSession> login({
    required String email,
    required String password,
    bool keepDemo = false,
  }) async {
    final response = await _auth.postAuthLogin(
      xClient: _xClient,
      loginRequest: LoginRequest(
        (b) => b
          ..email = email
          ..password = password
          ..demoToken = keepDemo ? _token.value : null,
      ),
    );
    return _keep(response.data!);
  }

  @override
  Future<AuthSession> startDemo() async {
    final response = await _auth.postAuthDemo(xClient: _xClient);
    return _keep(response.data!);
  }

  @override
  Future<AuthSession> signInWithGoogle(
    String idToken, {
    bool keepDemo = false,
  }) async {
    final response = await _auth.postAuthGoogle(
      xClient: _xClient,
      googleRequest: GoogleRequest(
        (b) => b
          ..idToken = idToken
          ..demoToken = keepDemo ? _token.value : null,
      ),
    );
    return _keep(response.data!);
  }

  @override
  Future<void> setPassword({String? current, required String newPassword}) =>
      _auth.postAuthPasswordChange(
        passwordChangeRequest: PasswordChangeRequest(
          (b) => b
            ..currentPassword = current
            ..newPassword = newPassword,
        ),
      );

  @override
  Future<void> requestReset(String email) => _auth.postAuthPasswordForgot(
    passwordForgotRequest: PasswordForgotRequest((b) => b..email = email),
  );

  @override
  Future<void> resetPassword({
    required String email,
    required String code,
    required String newPassword,
  }) => _auth.postAuthPasswordReset(
    passwordResetRequest: PasswordResetRequest(
      (b) => b
        ..email = email
        ..code = code
        ..newPassword = newPassword,
    ),
  );

  @override
  Future<void> deleteAccount({String? password, String? googleIdToken}) async {
    await _auth.deleteMe(
      xClient: _xClient,
      deleteAccountRequest: DeleteAccountRequest(
        (b) => b
          ..password = password
          ..googleIdToken = googleIdToken,
      ),
    );
    await _store.clear();
    _token.value = null;
  }

  @override
  Future<List<Space>> spaces() async =>
      (await _auth.listSpaces()).data!.items.toList();

  @override
  Future<Space> createSpace(String name) async => (await _auth.createSpace(
    spaceCreate: SpaceCreate((b) => b..name = name),
  )).data!;

  @override
  Future<Space> createSampleSpace({required String idempotencyKey}) async =>
      (await _auth.createSampleSpace(idempotencyKey: idempotencyKey)).data!;

  @override
  Future<void> deleteSpace(String id) => _auth.deleteSpace(spaceId: id);

  @override
  Future<AuthSession> switchSpace(String id) async {
    final stored = await _store.read();
    final response = await _auth.postAuthSpace(
      xClient: _xClient,
      spaceSwitchRequest: SpaceSwitchRequest(
        (b) => b
          ..spaceId = id
          ..refreshToken = stored,
      ),
    );
    return _keep(response.data!);
  }

  @override
  Future<AuthSession?> restore() async {
    final stored = await _store.read();
    if (!_platform.isWeb && stored == null) return null;
    try {
      final response = await _auth.postAuthRefresh(
        xClient: _xClient,
        refreshRequest: _body(stored),
      );
      return _keep(response.data!);
    } on DioException catch (e) {
      if (e.response?.statusCode != 401) rethrow;
      await _store.clear();
      _token.value = null;
      return null;
    }
  }

  @override
  Future<void> logout() async {
    try {
      await _auth.postAuthLogout(
        xClient: _xClient,
        refreshRequest: _body(await _store.read()),
      );
    } on DioException {
      // Signing out locally must not depend on the network.
    } finally {
      await _store.clear();
      _token.value = null;
    }
  }

  RefreshRequest? _body(String? refreshToken) => refreshToken == null
      ? null
      : RefreshRequest((b) => b..refreshToken = refreshToken);

  Future<AuthSession> _keep(Session session) async {
    final refresh = session.refreshToken;
    if (refresh != null) await _store.write(refresh);
    _token
      ..value = session.accessToken
      ..userId = session.user.id;
    return AuthSession(accessToken: session.accessToken, user: session.user);
  }
}

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => ApiAuthRepository(
    ref.watch(simpulApiProvider),
    ref.watch(platformCapabilitiesProvider),
    ref.watch(tokenStoreProvider),
    ref.watch(accessTokenHolderProvider),
  ),
);
