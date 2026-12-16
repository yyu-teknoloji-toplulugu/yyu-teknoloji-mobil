// ============================================================================
// DOSYA: lib/features/notifications/presentation/screens/notifications_screen.dart
// GÖREV: Issue #11 — Bildirim Merkezi Ekranı
// ============================================================================

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/models/app_notification_dto.dart';
import '../../../../shared/widgets/empty_view.dart';
import '../../../../shared/widgets/error_view.dart';
import '../../../../shared/widgets/loading_view.dart';
import '../../domain/push_routing.dart';
import '../providers/notifications_controller.dart';

class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  static const Color _navy900 = Color(0xFF0B1F3A);
  static const Color _electric600 = Color(0xFF1D5EFF);
  static const Color _electric100 = Color(0xFFE8F0FF);
  static const Color _gray50 = Color(0xFFF6F8FB);
  static const Color _gray200 = Color(0xFFDCE3EE);
  static const Color _gray600 = Color(0xFF4E5D75);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notificationsAsync = ref.watch(notificationsControllerProvider);
    final hasUnread = notificationsAsync.value?.any((n) => !n.isRead) ?? false;

    return Scaffold(
      backgroundColor: _gray50,
      appBar: AppBar(
        title: const Text('Bildirimler'),
        actions: [
          if (hasUnread)
            TextButton(
              key: const Key('notifications_mark_all_read'),
              onPressed: () => ref
                  .read(notificationsControllerProvider.notifier)
                  .markAllAsRead(),
              child: const Text('Tümünü Okundu Yap'),
            ),
        ],
      ),
      body: notificationsAsync.when(
        loading: () => const LoadingView(message: 'Bildirimler yükleniyor...'),
        error: (error, _) => ErrorView(
          message: error.toString(),
          onRetry: () =>
              ref.read(notificationsControllerProvider.notifier).refresh(),
        ),
        data: (items) {
          if (items.isEmpty) {
            return const EmptyView(
              message: 'Henüz bildiriminiz bulunmuyor.',
              icon: Icons.notifications_none_rounded,
            );
          }

          return RefreshIndicator(
            onRefresh: () =>
                ref.read(notificationsControllerProvider.notifier).refresh(),
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
              itemCount: items.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final item = items[index];
                return _NotificationTile(
                  notification: item,
                  onTap: () async {
                    if (!item.isRead) {
                      await ref
                          .read(notificationsControllerProvider.notifier)
                          .markAsRead(item.id);
                    }
                    if (context.mounted) {
                      context.push(resolveNotificationTargetRoute(item));
                    }
                  },
                );
              },
            ),
          );
        },
      ),
    );
  }
}

class _NotificationTile extends StatelessWidget {
  const _NotificationTile({required this.notification, required this.onTap});

  final AppNotificationDto notification;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isUnread = !notification.isRead;
    final radius = BorderRadius.circular(AppSpacing.radiusLg);

    final iconData = switch (notification.type) {
      AppNotificationType.event => Icons.event_available_outlined,
      AppNotificationType.blog => Icons.article_outlined,
      AppNotificationType.news => Icons.campaign_outlined,
      AppNotificationType.application => Icons.verified_user_outlined,
      null => Icons.notifications_outlined,
    };

    return Material(
      color: isUnread ? const Color(0xFFF3F7FF) : Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: BorderSide(
          color: isUnread
              ? NotificationsScreen._electric600.withValues(alpha: 0.35)
              : NotificationsScreen._gray200,
        ),
      ),
      child: InkWell(
        key: Key('notification_tile_${notification.id}'),
        onTap: onTap,
        borderRadius: radius,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: isUnread
                      ? NotificationsScreen._electric100
                      : NotificationsScreen._gray50,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                ),
                child: Icon(
                  iconData,
                  size: 20,
                  color: NotificationsScreen._electric600,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            notification.title,
                            style: TextStyle(
                              fontSize: 14.5,
                              fontWeight: isUnread
                                  ? FontWeight.w700
                                  : FontWeight.w600,
                              color: NotificationsScreen._navy900,
                            ),
                          ),
                        ),
                        if (isUnread)
                          Container(
                            width: 8,
                            height: 8,
                            decoration: const BoxDecoration(
                              color: NotificationsScreen._electric600,
                              shape: BoxShape.circle,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      notification.body,
                      style: const TextStyle(
                        fontSize: 13,
                        color: NotificationsScreen._gray600,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
