import 'dart:async';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config/firebase_initializer.dart';
import '../domain/notification_deep_link.dart';
import '../domain/notifications_repository.dart';
import 'notifications_repository_impl.dart';

/// FCM izin isteme, cihaz token kaydı, token yenileme ve bildirim açılış
/// yönlendirmelerini yöneten servis.
class FcmPushService {
  FcmPushService({
    required this._repository,
    required this._isFcmReady,
    this._messaging,
  });

  final NotificationsRepository _repository;
  final bool _isFcmReady;
  final FirebaseMessaging? _messaging;

  StreamSubscription<String>? _tokenRefreshSub;
  StreamSubscription<RemoteMessage>? _openedAppSub;
  String? _lastRegisteredToken;

  String get _platformLabel {
    if (kIsWeb) return 'WEB';
    return switch (defaultTargetPlatform) {
      TargetPlatform.iOS => 'IOS',
      TargetPlatform.android => 'ANDROID',
      _ => 'OTHER',
    };
  }

  /// FCM hazırsa bildirim izni ister, token'ı kaydeder ve dinleyicileri başlatır.
  Future<void> initialize({
    void Function(String route)? onDeepLink,
  }) async {
    if (!_isFcmReady) return;
    final fcm = _messaging ?? FirebaseMessaging.instance;

    try {
      final settings = await fcm.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );
      if (settings.authorizationStatus == AuthorizationStatus.denied) {
        return;
      }

      _tokenRefreshSub?.cancel();
      _tokenRefreshSub = fcm.onRegistered.listen((newToken) {
        if (newToken.isEmpty) return;
        _lastRegisteredToken = newToken;
        _repository.registerDeviceToken(
          token: newToken,
          platform: _platformLabel,
        );
      });

      await fcm.register();

      if (onDeepLink != null) {
        final initialMessage = await fcm.getInitialMessage();
        if (initialMessage != null) {
          onDeepLink(resolveFcmDataRoute(initialMessage.data));
        }

        _openedAppSub?.cancel();
        _openedAppSub = FirebaseMessaging.onMessageOpenedApp.listen((msg) {
          onDeepLink(resolveFcmDataRoute(msg.data));
        });
      }
    } on Object {
      // Güvenlik kuralı: Token veya teknik hata detayı loglanmaz.
    }
  }

  /// Çıkış yapıldığında cihaz FCM token'ını sunucudan pasifleştirir.
  Future<void> deactivateOnLogout() async {
    final token = _lastRegisteredToken;
    if (token == null || token.isEmpty) return;
    _lastRegisteredToken = null;
    try {
      await _repository.deactivateDeviceToken(token: token);
    } on Object {
      // Çıkış akışını engellemez.
    }
  }

  void dispose() {
    _tokenRefreshSub?.cancel();
    _openedAppSub?.cancel();
  }
}

final fcmPushServiceProvider = Provider<FcmPushService>((ref) {
  final service = FcmPushService(
    repository: ref.watch(notificationsRepositoryProvider),
    isFcmReady: ref.watch(isFcmReadyProvider),
  );
  ref.onDispose(service.dispose);
  return service;
});
