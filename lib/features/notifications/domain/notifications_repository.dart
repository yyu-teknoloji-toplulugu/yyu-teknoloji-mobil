import '../../../shared/models/app_notification_dto.dart';

/// Bildirim Merkezi ve cihaz push token yönetimi sözleşmesi.
abstract interface class NotificationsRepository {
  Future<List<AppNotificationDto>> getNotifications();

  Future<void> markAsRead(String notificationId);

  Future<void> registerDeviceToken({
    required String token,
    required String platform,
  });

  Future<void> deactivateDeviceToken({
    required String token,
  });
}
