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
  PluginGoogleAuth(this._webClientId, this._platform);

  final String _webClientId;
  final PlatformCapabilities _platform;
  Future<void>? _init;

  GoogleSignIn get _google => GoogleSignIn.instance;

  /// The plugin may only be initialized once per app run.
  @override
  Future<void> init() => _init ??= _google.initialize(
    // Web takes the web client id as its own; Android needs it as the server
    // id so the ID token's audience is the one the API verifies.
    clientId: _platform.isWeb ? _webClientId : null,
    serverClientId: _platform.isWeb ? null : _webClientId,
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

final googleWebClientIdProvider = Provider<String>(
  (ref) => AppConfig.fromEnvironment().googleWebClientId,
);

final googleAuthProvider = Provider<GoogleAuth>(
  (ref) => PluginGoogleAuth(
    ref.watch(googleWebClientIdProvider),
    ref.watch(platformCapabilitiesProvider),
  ),
);
