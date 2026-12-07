/// Build-time configuration from `--dart-define` (spec 15.1).
class AppConfig {
  const AppConfig({
    required this.appEnv,
    required this.apiBaseUrl,
    this.googleWebClientId = '',
  });

  factory AppConfig.fromEnvironment() => const AppConfig(
    appEnv: String.fromEnvironment('APP_ENV', defaultValue: 'local'),
    apiBaseUrl: String.fromEnvironment(
      'API_BASE_URL',
      defaultValue: 'http://localhost:8080/api/v1',
    ),
    googleWebClientId: String.fromEnvironment('GOOGLE_WEB_CLIENT_ID'),
  );

  final String appEnv;
  final String apiBaseUrl;

  /// OAuth web client id; empty hides Google sign-in.
  final String googleWebClientId;
}
