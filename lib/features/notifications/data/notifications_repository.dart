// ============================================================================
// DOSYA: lib/features/notifications/data/notifications_repository.dart
// GÖREV: Issue #11 — Bildirim Merkezi & FCM Device Token Veri Katmanı
// ============================================================================

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/network/dio_client.dart';
import '../../../core/network/mock_repository.dart';
import '../../../shared/models/app_notification_dto.dart';
import '../../../shared/models/json_helpers.dart';

abstract interface class NotificationsRepository {
  Future<List<AppNotificationDto>> fetchNotifications();
  Future<void> markAsRead(String notificationId);
  Future<void> markAllAsRead();
  Future<void> registerDeviceToken({
    required String fcmToken,
    required String platform,
  });
  Future<void> deactivateDeviceToken();
}

class MockNotificationsRepository implements NotificationsRepository {
  MockNotificationsRepository(this._mockRepository);

  final MockRepository _mockRepository;
  final Set<String> _readIds = {};
  bool _allRead = false;

  @override
  Future<List<AppNotificationDto>> fetchNotifications() async {
    final items = await _mockRepository.getNotifications();
    return items
        .map(
          (n) => (_allRead || _readIds.contains(n.id))
              ? AppNotificationDto(
                  id: n.id,
                  title: n.title,
                  body: n.body,
                  type: n.type,
                  targetId: n.targetId,
                  isRead: true,
                  readAt: n.readAt ?? DateTime.now().toUtc(),
                  createdAt: n.createdAt,
                )
              : n,
        )
        .toList(growable: false);
  }

  @override
  Future<void> markAsRead(String notificationId) async {
    _readIds.add(notificationId);
  }

  @override
  Future<void> markAllAsRead() async {
    _allRead = true;
  }

  @override
  Future<void> registerDeviceToken({
    required String fcmToken,
    required String platform,
  }) async {}

  @override
  Future<void> deactivateDeviceToken() async {}
}

class RemoteNotificationsRepository implements NotificationsRepository {
  const RemoteNotificationsRepository(this._dioClient);

  final DioClient _dioClient;

  @override
  Future<List<AppNotificationDto>> fetchNotifications() async {
    try {
      final response = await _dioClient.get<Map<String, dynamic>>(
        '/me/notifications',
      );
      final data = response.data?['data'];
      final list = (data is Map<String, dynamic> && data['items'] is List)
          ? data['items']
          : (data ?? const <dynamic>[]);
      return JsonHelpers.parseList(list, AppNotificationDto.fromJson);
    } on AppException {
      rethrow;
    } catch (_) {
      throw const UnknownAppException(
        message: 'Bildirimler yüklenemedi. Lütfen tekrar deneyin.',
      );
    }
  }

  @override
  Future<void> markAsRead(String notificationId) async {
    try {
      await _dioClient.patch<void>('/me/notifications/$notificationId/read');
    } on AppException {
      rethrow;
    } catch (_) {
      throw const UnknownAppException(
        message: 'Bildirim durumu güncellenemedi.',
      );
    }
  }

  @override
  Future<void> markAllAsRead() async {
    try {
      await _dioClient.patch<void>('/me/notifications/read-all');
    } on AppException {
      rethrow;
    } catch (_) {
      throw const UnknownAppException(
        message: 'Bildirimler okundu olarak işaretlenemedi.',
      );
    }
  }

  @override
  Future<void> registerDeviceToken({
    required String fcmToken,
    required String platform,
  }) async {
    if (fcmToken.trim().isEmpty) return;
    try {
      // GÜVENLİK: FCM token konsola yazdırılmaz, yalnızca şifreli HTTPS ile sunucuya iletilir.
      await _dioClient.post<void>(
        '/me/device-tokens',
        data: <String, dynamic>{'token': fcmToken, 'platform': platform},
      );
    } catch (_) {
      // Cihaz token kaydı başarısız olursa uygulama akışını kesmez.
    }
  }

  @override
  Future<void> deactivateDeviceToken() async {
    try {
      await _dioClient.delete<void>('/me/device-tokens');
    } catch (_) {
      // Sessiz güvenli geri dönüş.
    }
  }
}

final notificationsRepositoryProvider = Provider<NotificationsRepository>((
  ref,
) {
  if (ref.watch(useMockApiProvider)) {
    return MockNotificationsRepository(ref.watch(mockRepositoryProvider));
  }
  return RemoteNotificationsRepository(ref.watch(dioClientProvider));
});
