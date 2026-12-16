import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Uygulama ortamı türleri (`dev` / `staging` / `prod`).
enum AppEnvironment {
  development,
  staging,
  production;

  /// Kısa ortam / Android & iOS flavor adı (`dev`, `staging`, `prod`).
  String get flavorName => switch (this) {
    AppEnvironment.development => 'dev',
    AppEnvironment.staging => 'staging',
    AppEnvironment.production => 'prod',
  };

  /// Ortam için önerilen `.env` dosya adı.
  String get defaultEnvFile => switch (this) {
    AppEnvironment.development => '.env.development',
    AppEnvironment.staging => '.env.staging',
    AppEnvironment.production => '.env.production',
  };

  /// Android flavor ile eşleşen paket kimliği.
  String get androidApplicationId => switch (this) {
    AppEnvironment.development => 'tr.edu.yyu.yyu_teknoloji_mobil.dev',
    AppEnvironment.staging => 'tr.edu.yyu.yyu_teknoloji_mobil.staging',
    AppEnvironment.production => 'tr.edu.yyu.yyu_teknoloji_mobil',
  };

  /// Ortam görünür uygulama başlığı.
  String get displayName => switch (this) {
    AppEnvironment.development => 'YYÜ Teknoloji (Dev)',
    AppEnvironment.staging => 'YYÜ Teknoloji (Staging)',
    AppEnvironment.production => 'YYÜ Teknoloji',
  };

  static AppEnvironment fromString(String value) {
    return switch (value.trim().toLowerCase()) {
      'staging' || 'stage' => AppEnvironment.staging,
      'production' || 'prod' => AppEnvironment.production,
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
    this.enableFcm = false,
    this.fcmDefaultChannelId = defaultFcmChannelId,
    this.fcmDefaultChannelName = defaultFcmChannelName,
  });

  static const String appEnvKey = 'APP_ENV';
  static const String apiBaseUrlKey = 'API_BASE_URL';
  static const String enableMockApiKey = 'ENABLE_MOCK_API';
  static const String apiTimeoutMsKey = 'API_TIMEOUT_MS';
  static const String enableFcmKey = 'ENABLE_FCM';
  static const String fcmDefaultChannelIdKey = 'FCM_DEFAULT_CHANNEL_ID';
  static const String fcmDefaultChannelNameKey = 'FCM_DEFAULT_CHANNEL_NAME';

  static const List<String> requiredKeys = <String>[
    appEnvKey,
    apiBaseUrlKey,
    enableMockApiKey,
    apiTimeoutMsKey,
    enableFcmKey,
    fcmDefaultChannelIdKey,
    fcmDefaultChannelNameKey,
  ];

  static const int defaultApiTimeoutMs = 15000;
  static const String defaultFcmChannelId = 'yyu_teknoloji_notifications';
  static const String defaultFcmChannelName = 'YYÜ Teknoloji Bildirimleri';

  static final RegExp _channelIdPattern = RegExp(r'^[a-z0-9_.-]+$');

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
  static const String _definedEnableFcm = String.fromEnvironment(enableFcmKey);
  static const String _definedFcmChannelId = String.fromEnvironment(
    fcmDefaultChannelIdKey,
  );
  static const String _definedFcmChannelName = String.fromEnvironment(
    fcmDefaultChannelNameKey,
  );

  static Map<String, String> get _dartDefineOverrides => <String, String>{
    if (_definedAppEnv.trim().isNotEmpty) appEnvKey: _definedAppEnv,
    if (_definedApiBaseUrl.trim().isNotEmpty) apiBaseUrlKey: _definedApiBaseUrl,
    if (_definedEnableMockApi.trim().isNotEmpty)
      enableMockApiKey: _definedEnableMockApi,
    if (_definedApiTimeoutMs.trim().isNotEmpty)
      apiTimeoutMsKey: _definedApiTimeoutMs,
    if (_definedEnableFcm.trim().isNotEmpty) enableFcmKey: _definedEnableFcm,
    if (_definedFcmChannelId.trim().isNotEmpty)
      fcmDefaultChannelIdKey: _definedFcmChannelId,
    if (_definedFcmChannelName.trim().isNotEmpty)
      fcmDefaultChannelNameKey: _definedFcmChannelName,
  };

  final AppEnvironment environment;
  final String apiBaseUrl;
  final bool enableMockApi;
  final int apiTimeoutMs;
  final bool enableFcm;
  final String fcmDefaultChannelId;
  final String fcmDefaultChannelName;

  bool get isDevelopment => environment == AppEnvironment.development;
  bool get isStaging => environment == AppEnvironment.staging;
  bool get isProduction => environment == AppEnvironment.production;

  String get flavorName => environment.flavorName;

  Duration get apiTimeout => Duration(milliseconds: apiTimeoutMs);

  /// Mevcut yapılandırmanın geçerli olup olmadığını döndürür.
  bool get isValid => validate().isEmpty;

  /// Gizli anahtar, token veya tam URL sızdırmadan güvenli özet üretir.
  Map<String, Object> toSafeDiagnosticMap() => <String, Object>{
    'environment': environment.name,
    'flavor': flavorName,
    'enableMockApi': enableMockApi,
    'enableFcm': enableFcm,
    'apiTimeoutMs': apiTimeoutMs,
    'hasApiBaseUrl': apiBaseUrl.trim().isNotEmpty,
    'fcmDefaultChannelId': fcmDefaultChannelId,
  };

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

    if (enableFcm) {
      final channelId = fcmDefaultChannelId.trim();
      if (channelId.isEmpty || !_channelIdPattern.hasMatch(channelId)) {
        errors.add(
          '$fcmDefaultChannelIdKey küçük harf, rakam veya _, ., - içermelidir.',
        );
      }
      if (fcmDefaultChannelName.trim().isEmpty) {
        errors.add('$fcmDefaultChannelNameKey boş bırakılamaz.');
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

    bool parseBool(String key, {required bool fallback}) {
      final raw = read(
        key,
        fallback: fallback ? 'true' : 'false',
      ).toLowerCase();
      return raw == 'true' || raw == '1';
    }

    final envRaw = read(appEnvKey, fallback: 'development');
    final environment = AppEnvironment.fromString(envRaw);
    final baseUrl = read(apiBaseUrlKey);
    final parsedMock = parseBool(enableMockApiKey, fallback: true);
    final parsedFcm = parseBool(enableFcmKey, fallback: false);
    final timeoutRaw = read(apiTimeoutMsKey);
    final parsedTimeout = int.tryParse(timeoutRaw);
    final fcmChannelId = read(
      fcmDefaultChannelIdKey,
      fallback: defaultFcmChannelId,
    );
    final fcmChannelName = read(
      fcmDefaultChannelNameKey,
      fallback: defaultFcmChannelName,
    );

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
      enableFcm: parsedFcm,
      fcmDefaultChannelId: fcmChannelId,
      fcmDefaultChannelName: fcmChannelName,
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
