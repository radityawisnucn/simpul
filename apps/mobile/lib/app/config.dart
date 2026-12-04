import 'package:flutter/foundation.dart';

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

/// The design gallery (ADR-0014): debug builds, or a profile/release web build
/// made with `--dart-define=SIMPUL_GALLERY=true` (`make gallery`).
const galleryEnabled = kDebugMode || bool.fromEnvironment('SIMPUL_GALLERY');
