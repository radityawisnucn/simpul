import 'package:flutter/services.dart' show appFlavor;
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The web build says it is staging with `--dart-define=APP_ENV=staging`; the
/// Android build also by `--flavor staging`.
bool isStagingBuild({required String appEnv, required String? flavor}) =>
    appEnv == 'staging' || flavor == 'staging';

final stagingBuildProvider = Provider<bool>(
  (ref) => isStagingBuild(
    appEnv: AppConfig.fromEnvironment().appEnv,
    flavor: appFlavor,
  ),
);

/// Build-time configuration from `--dart-define` (spec 15.1).
class AppConfig {
  const AppConfig({
    required this.appEnv,
    required this.apiBaseUrl,
    this.googleWebClientId = '',
    this.googleIosClientId = '',
  });

  factory AppConfig.fromEnvironment() => const AppConfig(
    appEnv: String.fromEnvironment('APP_ENV', defaultValue: 'local'),
    apiBaseUrl: String.fromEnvironment(
      'API_BASE_URL',
      defaultValue: 'http://localhost:8080/api/v1',
    ),
    googleWebClientId: String.fromEnvironment('GOOGLE_WEB_CLIENT_ID'),
    googleIosClientId: String.fromEnvironment('GOOGLE_IOS_CLIENT_ID'),
  );

  final String appEnv;
  final String apiBaseUrl;

  /// OAuth web client id, for the web and Android; empty hides Google sign-in.
  final String googleWebClientId;

  /// The one of the iPhone app. Its URL scheme is in `ios/Flutter/Signing.xcconfig`
  /// and must be of the same client, or iOS ends the app when Google opens.
  final String googleIosClientId;
}
