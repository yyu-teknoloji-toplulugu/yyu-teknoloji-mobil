import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'env_config.dart';
import 'firebase_env_config.dart';

/// Firebase/FCM başlatma aşamasının durumları.
enum FirebaseBootstrapStatus {
  /// `ENABLE_FCM=false` olduğu için bilinçli olarak başlatılmadı.
  disabled,

  /// Firebase başarıyla başlatıldı ve FCM kullanıma hazır.
  initialized,

  /// Yapılandırma eksik olduğu için uygulama çökmeden atlandı.
  skippedNotConfigured,

  /// Başlatma sırasında beklenmeyen bir hata oluştu.
  failed,
}

/// Uygulama başlangıcındaki Firebase/FCM başlatma sonucu.
///
/// `#11` (Bildirim Merkezi & FCM) modülü bu sonuç üzerinden push token kaydı
/// ve bildirim dinleyicilerini güvenli şekilde devreye alabilir.
class FirebaseBootstrapResult {
  const FirebaseBootstrapResult({
    required this.status,
    this.usedExplicitOptions = false,
    this.reason,
  });

  const FirebaseBootstrapResult.disabled([String? reason])
    : status = FirebaseBootstrapStatus.disabled,
      usedExplicitOptions = false,
      reason = reason ?? 'FCM ortam bayrağı kapalı (ENABLE_FCM=false).';

  final FirebaseBootstrapStatus status;
  final bool usedExplicitOptions;
  final String? reason;

  bool get isReady => status == FirebaseBootstrapStatus.initialized;
}

/// Arka planda gelen FCM bildirimleri için top-level işleyici.
///
/// Güvenlik kuralı gereği token veya kişisel veri kesinlikle loglanmaz.
@pragma('vm:entry-point')
Future<void> yyuFirebaseMessagingBackgroundHandler(
  RemoteMessage message,
) async {
  try {
    if (Firebase.apps.isEmpty) {
      await Firebase.initializeApp();
    }
  } on Object {
    // Yapılandırması eksik ortamlarda arka plan isolate'inin çökmesi engellenir.
  }
}

typedef FirebaseInitCallback = Future<void> Function(FirebaseOptions? options);
typedef BackgroundHandlerRegistrar = void Function(
  BackgroundMessageHandler handler,
);

/// Ortam bayrağı (`ENABLE_FCM`) ve yerel/CI yapılandırmasına göre Firebase'i
/// çökme riski olmadan (graceful degradation) başlatan yardımcı sınıf.
class FirebaseInitializer {
  const FirebaseInitializer._();

  static bool get _defaultSupportsNativeConfig =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  static Future<void> _defaultInitializeApp(FirebaseOptions? options) async {
    if (Firebase.apps.isNotEmpty) {
      return;
    }
    if (options != null) {
      await Firebase.initializeApp(options: options);
      return;
    }
    await Firebase.initializeApp();
  }

  static void _defaultRegisterBackgroundHandler(
    BackgroundMessageHandler handler,
  ) {
    FirebaseMessaging.onBackgroundMessage(handler);
  }

  static Future<FirebaseBootstrapResult> initialize({
    required EnvConfig envConfig,
    required FirebaseEnvConfig firebaseEnvConfig,
    FirebaseInitCallback? initializeApp,
    BackgroundHandlerRegistrar? registerBackgroundHandler,
    bool? supportsNativeDefaultConfig,
  }) async {
    if (!envConfig.enableFcm) {
      return const FirebaseBootstrapResult.disabled();
    }

    final envErrors = firebaseEnvConfig.validate();
    if (envErrors.isNotEmpty) {
      return FirebaseBootstrapResult(
        status: FirebaseBootstrapStatus.skippedNotConfigured,
        reason: envErrors.first,
      );
    }

    final initFn = initializeApp ?? _defaultInitializeApp;
    final registerBg =
        registerBackgroundHandler ?? _defaultRegisterBackgroundHandler;
    final nativeSupported =
        supportsNativeDefaultConfig ?? _defaultSupportsNativeConfig;
    final explicitOptions = firebaseEnvConfig.toFirebaseOptions();

    if (explicitOptions == null && !nativeSupported) {
      return const FirebaseBootstrapResult(
        status: FirebaseBootstrapStatus.skippedNotConfigured,
        reason: 'Bu platformda açık Firebase ortam anahtarları tanımlı değil.',
      );
    }

    try {
      await initFn(explicitOptions);
      if (nativeSupported) {
        registerBg(yyuFirebaseMessagingBackgroundHandler);
      }

      return FirebaseBootstrapResult(
        status: FirebaseBootstrapStatus.initialized,
        usedExplicitOptions: explicitOptions != null,
      );
    } on FirebaseException catch (e) {
      final isMissingConfig =
          e.code == 'no-app' ||
          e.code == 'not-initialized' ||
          e.code == 'invalid-credential' ||
          (e.message?.toLowerCase().contains('google-services') ?? false);
      return FirebaseBootstrapResult(
        status: isMissingConfig
            ? FirebaseBootstrapStatus.skippedNotConfigured
            : FirebaseBootstrapStatus.failed,
        usedExplicitOptions: explicitOptions != null,
        reason: 'Firebase başlatılamadı (kod: ${e.code}).',
      );
    } on Object {
      return FirebaseBootstrapResult(
        status: FirebaseBootstrapStatus.failed,
        usedExplicitOptions: explicitOptions != null,
        reason: 'Firebase başlatma sırasında beklenmeyen bir hata oluştu.',
      );
    }
  }
}

/// `main.dart` içinde başlatma sonucu ile override edilen merkezi provider.
final firebaseBootstrapResultProvider = Provider<FirebaseBootstrapResult>((
  ref,
) {
  return const FirebaseBootstrapResult.disabled();
});

/// FCM altyapısının aktif ve kullanıma hazır olup olmadığını döndürür.
final isFcmReadyProvider = Provider<bool>((ref) {
  return ref.watch(firebaseBootstrapResultProvider).isReady;
});
