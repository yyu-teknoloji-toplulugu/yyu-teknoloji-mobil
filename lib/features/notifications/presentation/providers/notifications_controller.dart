// ============================================================================
// DOSYA: lib/features/notifications/presentation/providers/notifications_controller.dart
// GÖREV: Issue #11 — Bildirim Merkezi Riverpod Durum Yönetimi
// ============================================================================

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/models/app_notification_dto.dart';
import '../../data/notifications_repository.dart';

class NotificationsController extends AsyncNotifier<List<AppNotificationDto>> {
  @override
  Future<List<AppNotificationDto>> build() {
    return ref.watch(notificationsRepositoryProvider).fetchNotifications();
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref.read(notificationsRepositoryProvider).fetchNotifications(),
    );
  }

  Future<void> markAsRead(String notificationId) async {
    await ref.read(notificationsRepositoryProvider).markAsRead(notificationId);
    final current = state.value;
    if (current == null) return;

    state = AsyncData(
      current
          .map(
            (n) => n.id == notificationId
                ? AppNotificationDto(
                    id: n.id,
                    title: n.title,
                    body: n.body,
                    type: n.type,
                    targetId: n.targetId,
                    isRead: true,
                    readAt: DateTime.now().toUtc(),
                    createdAt: n.createdAt,
                  )
                : n,
          )
          .toList(growable: false),
    );
  }

  Future<void> markAllAsRead() async {
    await ref.read(notificationsRepositoryProvider).markAllAsRead();
    final current = state.value;
    if (current == null) return;

    final now = DateTime.now().toUtc();
    state = AsyncData(
      current
          .map(
            (n) => AppNotificationDto(
              id: n.id,
              title: n.title,
              body: n.body,
              type: n.type,
              targetId: n.targetId,
              isRead: true,
              readAt: n.readAt ?? now,
              createdAt: n.createdAt,
            ),
          )
          .toList(growable: false),
    );
  }
}

final notificationsControllerProvider =
    AsyncNotifierProvider<NotificationsController, List<AppNotificationDto>>(
      NotificationsController.new,
    );
