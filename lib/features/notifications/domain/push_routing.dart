// ============================================================================
// DOSYA: lib/features/notifications/domain/push_routing.dart
// GÖREV: Issue #11 — FCM Push Bildirimi ve Bildirim Merkezi Rota Çözümleyicisi
// ============================================================================

import '../../../core/router/route_names.dart';
import '../../../shared/models/app_notification_dto.dart';

/// Bildirime tıklandığında uygulamanın gideceği hedef GoRouter yolunu belirler.
String resolveNotificationTargetRoute(AppNotificationDto notification) {
  final target = notification.targetId?.trim() ?? '';

  return switch (notification.type) {
    AppNotificationType.event =>
      target.isNotEmpty ? '/events/$target' : RouteNames.events,
    AppNotificationType.blog || AppNotificationType.news =>
      target.isNotEmpty ? '/blog/$target' : RouteNames.blog,
    AppNotificationType.application => RouteNames.profile,
    null => RouteNames.home,
  };
}
