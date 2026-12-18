import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/models/app_notification_dto.dart';
import '../../data/notifications_repository_impl.dart';

/// Bildirim Merkezi listesini ve okundu işaretleme akışını yöneten controller.
class NotificationsController extends AsyncNotifier<List<AppNotificationDto>> {
  @override
  Future<List<AppNotificationDto>> build() {
    return ref.watch(notificationsRepositoryProvider).getNotifications();
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref.read(notificationsRepositoryProvider).getNotifications(),
    );
  }

  Future<void> markAsRead(String notificationId) async {
    await ref.read(notificationsRepositoryProvider).markAsRead(notificationId);
    final current = state.value;
    if (current == null) return;

    final now = DateTime.now().toUtc();
    state = AsyncData([
      for (final item in current)
        if (item.id == notificationId && !item.isRead)
          AppNotificationDto(
            id: item.id,
            title: item.title,
            body: item.body,
            type: item.type,
            targetId: item.targetId,
            isRead: true,
            readAt: now,
            createdAt: item.createdAt,
          )
        else
          item,
    ]);
  }
}

final notificationsControllerProvider = AsyncNotifierProvider<
    NotificationsController, List<AppNotificationDto>>(
  NotificationsController.new,
);

/// Okunmamış bildirim sayısını hesaplayan provider.
final unreadNotificationsCountProvider = Provider<int>((ref) {
  final items = ref.watch(notificationsControllerProvider).value;
  if (items == null) return 0;
  return items.where((item) => !item.isRead).length;
});
