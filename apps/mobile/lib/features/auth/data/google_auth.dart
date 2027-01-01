import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../../../app/config.dart';
import '../../../core/platform_capabilities.dart';

/// Google identity for sign-in: emits ID tokens for `POST /auth/google`.
abstract interface class GoogleAuth {
  Future<void> init();
  Stream<String> get idTokens;

  /// False on web, where only the rendered Google button can start sign-in.
  bool get canAuthenticate;
  Future<void> authenticate();
}

class PluginGoogleAuth implements GoogleAuth {
  PluginGoogleAuth(this._clientId, this._platform);

  final String _clientId;
  final PlatformCapabilities _platform;
  Future<void>? _init;

  GoogleSignIn get _google => GoogleSignIn.instance;

  /// The plugin may only be initialized once per app run.
  @override
  Future<void> init() => _init ??= _google.initialize(
    // Android names the web's id as the server's, so the ID token's audience is
    // the one the API verifies. The API knows the web's and the iPhone's own.
    clientId: _platform.hasOwnGoogleClient ? _clientId : null,
    serverClientId: _platform.hasOwnGoogleClient ? null : _clientId,
  );

  @override
  Stream<String> get idTokens => _google.authenticationEvents
      .expand(
        (event) => switch (event) {
          GoogleSignInAuthenticationEventSignIn(:final user) => [
            ?user.authentication.idToken,
          ],
          GoogleSignInAuthenticationEventSignOut() => const <String>[],
        },
      )
      .handleError(
        (_) {},
        test: (e) =>
            e is GoogleSignInException &&
            e.code == GoogleSignInExceptionCode.canceled,
      );

  @override
  bool get canAuthenticate => _google.supportsAuthenticate();

  /// The result and any error also arrive through [idTokens].
  @override
  Future<void> authenticate() =>
      _google.authenticate().then((_) {}, onError: (_) {});
}

/// The client id this platform signs in with; empty where there is none.
final googleClientIdProvider = Provider<String>((ref) {
  final config = AppConfig.fromEnvironment();
  final platform = ref.watch(platformCapabilitiesProvider);
  return platform.hasOwnGoogleClient && !platform.isWeb
      ? config.googleIosClientId
      : config.googleWebClientId;
});

final googleAuthProvider = Provider<GoogleAuth>(
  (ref) => PluginGoogleAuth(
    ref.watch(googleClientIdProvider),
    ref.watch(platformCapabilitiesProvider),
  ),
);
