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

/// `.env` (`flutter_dotenv`) ve `--dart-define` üzerinden okunan merkezi
/// uygulama yapılandırması.
///
/// Öncelik sırası: `--dart-define` > `.env` > güvenli varsayılan değerler.
/// Güvenlik kuralı gereği kaynak kod içine sabit (hardcoded) API adresi veya
/// gizli anahtar yazılmaz.
class EnvConfig {
  const EnvConfig({
    required this.environment,
    required this.apiBaseUrl,
    required this.enableMockApi,
    required this.apiTimeoutMs,
  });

  static const String appEnvKey = 'APP_ENV';
  static const String apiBaseUrlKey = 'API_BASE_URL';
  static const String enableMockApiKey = 'ENABLE_MOCK_API';
  static const String apiTimeoutMsKey = 'API_TIMEOUT_MS';

  static const List<String> requiredKeys = <String>[
    appEnvKey,
    apiBaseUrlKey,
    enableMockApiKey,
    apiTimeoutMsKey,
  ];

  static const int defaultApiTimeoutMs = 15000;

  static const String defaultEnvFileName = String.fromEnvironment(
    'ENV_FILE',
    defaultValue: '.env',
  );

  static const String _definedAppEnv = String.fromEnvironment(appEnvKey);
  static const String _definedApiBaseUrl = String.fromEnvironment(
    apiBaseUrlKey,
  );
  static const String _definedEnableMockApi = String.fromEnvironment(
    enableMockApiKey,
  );
  static const String _definedApiTimeoutMs = String.fromEnvironment(
    apiTimeoutMsKey,
  );

  static Map<String, String> get _dartDefineOverrides => <String, String>{
    if (_definedAppEnv.trim().isNotEmpty) appEnvKey: _definedAppEnv,
    if (_definedApiBaseUrl.trim().isNotEmpty) apiBaseUrlKey: _definedApiBaseUrl,
    if (_definedEnableMockApi.trim().isNotEmpty)
      enableMockApiKey: _definedEnableMockApi,
    if (_definedApiTimeoutMs.trim().isNotEmpty)
      apiTimeoutMsKey: _definedApiTimeoutMs,
  };

  final AppEnvironment environment;
  final String apiBaseUrl;
  final bool enableMockApi;
  final int apiTimeoutMs;

  bool get isDevelopment => environment == AppEnvironment.development;
  bool get isStaging => environment == AppEnvironment.staging;
  bool get isProduction => environment == AppEnvironment.production;

  Duration get apiTimeout => Duration(milliseconds: apiTimeoutMs);

  /// Mevcut yapılandırmanın geçerli olup olmadığını döndürür.
  bool get isValid => validate().isEmpty;

  /// Ortam yapılandırma hatalarını kullanıcıya/geliştiriciye teknik sır
  /// sızdırmadan listeler.
  List<String> validate() {
    final errors = <String>[];

    if (apiTimeoutMs <= 0) {
      errors.add('$apiTimeoutMsKey pozitif bir tam sayı olmalıdır.');
    }

    final requiresApiUrl = isProduction || !enableMockApi;
    if (requiresApiUrl) {
      if (apiBaseUrl.isEmpty) {
        errors.add('$apiBaseUrlKey tanımlanmalıdır.');
      } else {
        final uri = Uri.tryParse(apiBaseUrl);
        final hasValidHost = uri != null && uri.host.isNotEmpty;
        final allowedSchemes = isProduction
            ? const <String>{'https'}
            : const <String>{'http', 'https'};

        if (!hasValidHost || !allowedSchemes.contains(uri.scheme)) {
          final schemeHint = isProduction
              ? 'https://'
              : 'http:// veya https://';
          errors.add(
            '$apiBaseUrlKey geçerli bir $schemeHint adresi olmalıdır.',
          );
        }
      }
    }

    return errors;
  }

  /// Verilen anahtar-değer haritalarından [EnvConfig] üretir.
  /// [overrides] haritasındaki boş olmayan değerler [values] değerlerini ezer.
  factory EnvConfig.fromMap(
    Map<String, String> values, {
    Map<String, String> overrides = const <String, String>{},
  }) {
    String read(String key, {String fallback = ''}) {
      final overrideValue = overrides[key]?.trim();
      if (overrideValue != null && overrideValue.isNotEmpty) {
        return overrideValue;
      }
      final mapValue = values[key]?.trim();
      if (mapValue != null && mapValue.isNotEmpty) {
        return mapValue;
      }
      return fallback;
    }

    final envRaw = read(appEnvKey, fallback: 'development');
    final environment = AppEnvironment.fromString(envRaw);
    final baseUrl = read(apiBaseUrlKey);
    final mockRaw = read(enableMockApiKey, fallback: 'true').toLowerCase();
    final parsedMock = mockRaw == 'true' || mockRaw == '1';
    final timeoutRaw = read(apiTimeoutMsKey);
    final parsedTimeout = int.tryParse(timeoutRaw);

    return EnvConfig(
      environment: environment,
      apiBaseUrl: baseUrl,
      // Production ortamında mock API güvenlik gereği daima kapalıdır.
      enableMockApi: environment == AppEnvironment.production
          ? false
          : parsedMock,
      apiTimeoutMs: parsedTimeout != null && parsedTimeout > 0
          ? parsedTimeout
          : defaultApiTimeoutMs,
    );
  }

  /// Yüklü `.env` değerleri ile `--dart-define` geçersiz kılmalarını birleştirir.
  factory EnvConfig.fromDotEnv() {
    final envValues = dotenv.isInitialized
        ? dotenv.env
        : const <String, String>{};
    return EnvConfig.fromMap(envValues, overrides: _dartDefineOverrides);
  }
}

final envConfigProvider = Provider<EnvConfig>((ref) {
  return EnvConfig.fromDotEnv();
});
