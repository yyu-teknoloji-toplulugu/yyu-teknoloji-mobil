import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Firebase yapılandırma değerlerini `--dart-define` ve `.env` kaynaklarından
/// okuyan merkezi sınıf.
///
/// Güvenlik kuralı gereği hiçbir Firebase API anahtarı veya proje sırrı kaynak
/// koda sabitlenmez. Android/iOS platformlarında yerel `google-services.json`
/// veya `GoogleService-Info.plist` kullanılıyorsa bu anahtarlar boş bırakılabilir.
class FirebaseEnvConfig {
  const FirebaseEnvConfig({
    this.apiKey = '',
    this.appId = '',
    this.messagingSenderId = '',
    this.projectId = '',
    this.storageBucket = '',
    this.iosBundleId = '',
    this.iosClientId = '',
    this.androidClientId = '',
  });

  static const String apiKeyKey = 'FIREBASE_API_KEY';
  static const String appIdKey = 'FIREBASE_APP_ID';
  static const String messagingSenderIdKey = 'FIREBASE_MESSAGING_SENDER_ID';
  static const String projectIdKey = 'FIREBASE_PROJECT_ID';
  static const String storageBucketKey = 'FIREBASE_STORAGE_BUCKET';
  static const String iosBundleIdKey = 'FIREBASE_IOS_BUNDLE_ID';
  static const String iosClientIdKey = 'FIREBASE_IOS_CLIENT_ID';
  static const String androidClientIdKey = 'FIREBASE_ANDROID_CLIENT_ID';

  static const List<String> requiredExplicitKeys = <String>[
    apiKeyKey,
    appIdKey,
    messagingSenderIdKey,
    projectIdKey,
  ];

  static const String _definedApiKey = String.fromEnvironment(apiKeyKey);
  static const String _definedAppId = String.fromEnvironment(appIdKey);
  static const String _definedMessagingSenderId = String.fromEnvironment(
    messagingSenderIdKey,
  );
  static const String _definedProjectId = String.fromEnvironment(projectIdKey);
  static const String _definedStorageBucket = String.fromEnvironment(
    storageBucketKey,
  );
  static const String _definedIosBundleId = String.fromEnvironment(
    iosBundleIdKey,
  );
  static const String _definedIosClientId = String.fromEnvironment(
    iosClientIdKey,
  );
  static const String _definedAndroidClientId = String.fromEnvironment(
    androidClientIdKey,
  );

  static Map<String, String> get _dartDefineOverrides => <String, String>{
    if (_definedApiKey.trim().isNotEmpty) apiKeyKey: _definedApiKey,
    if (_definedAppId.trim().isNotEmpty) appIdKey: _definedAppId,
    if (_definedMessagingSenderId.trim().isNotEmpty)
      messagingSenderIdKey: _definedMessagingSenderId,
    if (_definedProjectId.trim().isNotEmpty) projectIdKey: _definedProjectId,
    if (_definedStorageBucket.trim().isNotEmpty)
      storageBucketKey: _definedStorageBucket,
    if (_definedIosBundleId.trim().isNotEmpty)
      iosBundleIdKey: _definedIosBundleId,
    if (_definedIosClientId.trim().isNotEmpty)
      iosClientIdKey: _definedIosClientId,
    if (_definedAndroidClientId.trim().isNotEmpty)
      androidClientIdKey: _definedAndroidClientId,
  };

  final String apiKey;
  final String appId;
  final String messagingSenderId;
  final String projectId;
  final String storageBucket;
  final String iosBundleId;
  final String iosClientId;
  final String androidClientId;

  /// En az bir çekirdek Firebase anahtarı verilmiş mi kontrol eder.
  bool get hasAnyExplicitKey =>
      apiKey.isNotEmpty ||
      appId.isNotEmpty ||
      messagingSenderId.isNotEmpty ||
      projectId.isNotEmpty;

  /// Açık [FirebaseOptions] üretmek için tüm zorunlu alanlar dolu mu kontrol eder.
  bool get hasCompleteExplicitOptions =>
      apiKey.isNotEmpty &&
      appId.isNotEmpty &&
      messagingSenderId.isNotEmpty &&
      projectId.isNotEmpty;

  /// Kısmi yapılandırma varsa eksik anahtar adlarını sır sızdırmadan döndürür.
  List<String> validate() {
    if (!hasAnyExplicitKey || hasCompleteExplicitOptions) {
      return const <String>[];
    }

    final missing = <String>[
      if (apiKey.isEmpty) apiKeyKey,
      if (appId.isEmpty) appIdKey,
      if (messagingSenderId.isEmpty) messagingSenderIdKey,
      if (projectId.isEmpty) projectIdKey,
    ];

    return <String>['Eksik Firebase ortam anahtarları: ${missing.join(', ')}'];
  }

  /// Tüm zorunlu anahtarlar mevcutsa [FirebaseOptions] döndürür; aksi halde `null`.
  FirebaseOptions? toFirebaseOptions() {
    if (!hasCompleteExplicitOptions) {
      return null;
    }

    return FirebaseOptions(
      apiKey: apiKey,
      appId: appId,
      messagingSenderId: messagingSenderId,
      projectId: projectId,
      storageBucket: storageBucket.isEmpty ? null : storageBucket,
      iosBundleId: iosBundleId.isEmpty ? null : iosBundleId,
      iosClientId: iosClientId.isEmpty ? null : iosClientId,
      androidClientId: androidClientId.isEmpty ? null : androidClientId,
    );
  }

  /// Hiçbir gizli değer içermeyen güvenli tanı özeti üretir.
  Map<String, Object> toSafeDiagnosticMap() => <String, Object>{
    'hasApiKey': apiKey.isNotEmpty,
    'hasAppId': appId.isNotEmpty,
    'hasMessagingSenderId': messagingSenderId.isNotEmpty,
    'hasProjectId': projectId.isNotEmpty,
    'hasCompleteExplicitOptions': hasCompleteExplicitOptions,
  };

  factory FirebaseEnvConfig.fromMap(
    Map<String, String> values, {
    Map<String, String> overrides = const <String, String>{},
  }) {
    String read(String key) {
      final overrideValue = overrides[key]?.trim();
      if (overrideValue != null && overrideValue.isNotEmpty) {
        return overrideValue;
      }
      final mapValue = values[key]?.trim();
      if (mapValue != null && mapValue.isNotEmpty) {
        return mapValue;
      }
      return '';
    }

    return FirebaseEnvConfig(
      apiKey: read(apiKeyKey),
      appId: read(appIdKey),
      messagingSenderId: read(messagingSenderIdKey),
      projectId: read(projectIdKey),
      storageBucket: read(storageBucketKey),
      iosBundleId: read(iosBundleIdKey),
      iosClientId: read(iosClientIdKey),
      androidClientId: read(androidClientIdKey),
    );
  }

  factory FirebaseEnvConfig.fromDotEnv() {
    final envValues = dotenv.isInitialized
        ? dotenv.env
        : const <String, String>{};
    return FirebaseEnvConfig.fromMap(
      envValues,
      overrides: _dartDefineOverrides,
    );
  }
}

final firebaseEnvConfigProvider = Provider<FirebaseEnvConfig>((ref) {
  return FirebaseEnvConfig.fromDotEnv();
});
