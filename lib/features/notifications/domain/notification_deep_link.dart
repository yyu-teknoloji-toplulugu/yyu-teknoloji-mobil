import '../../../core/router/route_names.dart';
import '../../../shared/models/app_notification_dto.dart';

/// Bildirim türüne ve `targetId` bilgisine göre hedef GoRouter yolunu çözer.
String resolveNotificationRoute({
  AppNotificationType? type,
  String? targetId,
}) {
  return switch (type) {
    AppNotificationType.event => RouteNames.events,
    AppNotificationType.blog || AppNotificationType.news => RouteNames.blog,
    AppNotificationType.application => RouteNames.profile,
    null => RouteNames.home,
  };
}

/// FCM `data` payload haritasından hedef rotayı çözer.
String resolveFcmDataRoute(Map<String, dynamic> data) {
  final rawType = data['type']?.toString();
  final targetId = data['targetId']?.toString();
  return resolveNotificationRoute(
    type: AppNotificationType.fromString(rawType),
    targetId: targetId,
  );
}
