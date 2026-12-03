/// Build-time configuration from `--dart-define` (spec 15.1).
class AppConfig {
  const AppConfig({required this.appEnv, required this.apiBaseUrl});

  factory AppConfig.fromEnvironment() => const AppConfig(
    appEnv: String.fromEnvironment('APP_ENV', defaultValue: 'local'),
    apiBaseUrl: String.fromEnvironment(
      'API_BASE_URL',
      defaultValue: 'http://localhost:8080/api/v1',
    ),
  );

  final String appEnv;
  final String apiBaseUrl;
}
