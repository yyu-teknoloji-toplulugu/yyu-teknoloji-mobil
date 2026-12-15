import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Uygulama ortamı türleri.
enum AppEnvironment {
  development,
  staging,
  production;

  static AppEnvironment fromString(String value) {
    return switch (value.trim().toLowerCase()) {
      'staging' => AppEnvironment.staging,
      'production' => AppEnvironment.production,
      _ => AppEnvironment.development,
    };
  }
}

/// `.env` üzerinden okunan merkezi uygulama yapılandırması.
class EnvConfig {
  const EnvConfig({
    required this.environment,
    required this.apiBaseUrl,
    required this.enableMockApi,
    required this.apiTimeoutMs,
  });

  final AppEnvironment environment;
  final String apiBaseUrl;
  final bool enableMockApi;
  final int apiTimeoutMs;

  bool get isDevelopment => environment == AppEnvironment.development;
  bool get isProduction => environment == AppEnvironment.production;

  Duration get apiTimeout => Duration(milliseconds: apiTimeoutMs);

  factory EnvConfig.fromDotEnv() {
    final envRaw = dotenv.env['APP_ENV'] ?? 'development';
    final baseUrl =
        dotenv.env['API_BASE_URL'] ?? 'http://10.0.2.2:3001/api/v1';
    final mockRaw = dotenv.env['ENABLE_MOCK_API'] ?? 'true';
    final timeoutRaw = dotenv.env['API_TIMEOUT_MS'] ?? '15000';

    return EnvConfig(
      environment: AppEnvironment.fromString(envRaw),
      apiBaseUrl: baseUrl.trim(),
      enableMockApi: mockRaw.trim().toLowerCase() == 'true',
      apiTimeoutMs: int.tryParse(timeoutRaw.trim()) ?? 15000,
    );
  }
}

final envConfigProvider = Provider<EnvConfig>((ref) {
  return EnvConfig.fromDotEnv();
});
