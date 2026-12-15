import 'json_helpers.dart';

/// Bildirim türü enum'ı.
/// NOT: Backend Issue #12'de planlanan sözleşmeye dayanır; henüz kesinleşmiş
/// backend API response sözleşmesi bulunmamaktadır.
enum AppNotificationType {
  event('EVENT'),
  blog('BLOG'),
  news('NEWS'),
  application('APPLICATION');

  const AppNotificationType(this.value);
  final String value;

  static AppNotificationType? fromString(String? value) {
    if (value == null) return null;
    for (final type in AppNotificationType.values) {
      if (type.value == value.toUpperCase()) {
        return type;
      }
    }
    return null;
  }
}

/// Uygulama bildirimi DTO modeli.
/// NOT: Bu model Backend Issue #12'de tanımlanan planlanan sözleşmeyi esas alır;
/// henüz kesinleşmiş backend API sözleşmesine dayanmamaktadır.
class AppNotificationDto {
  const AppNotificationDto({
    required this.id,
    required this.title,
    required this.body,
    this.type,
    this.targetId,
    required this.isRead,
    this.createdAt,
  });

  final String id;
  final String title;
  final String body;
  final AppNotificationType? type;
  final String? targetId;
  final bool isRead;
  final DateTime? createdAt;

  factory AppNotificationDto.fromJson(Map<String, dynamic> json) {
    return AppNotificationDto(
      id: JsonHelpers.parseRequiredString(
        json,
        'id',
        context: 'AppNotificationDto',
      ),
      title: JsonHelpers.parseRequiredString(
        json,
        'title',
        context: 'AppNotificationDto',
      ),
      body: JsonHelpers.parseRequiredString(
        json,
        'body',
        context: 'AppNotificationDto',
      ),
      type: AppNotificationType.fromString(json['type'] as String?),
      targetId: json['targetId']?.toString(),
      isRead: JsonHelpers.parseRequiredBool(
        json,
        'isRead',
        context: 'AppNotificationDto',
      ),
      createdAt: JsonHelpers.parseDateTimeNullable(json['createdAt']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'body': body,
      if (type != null) 'type': type!.value,
      if (targetId != null) 'targetId': targetId,
      'isRead': isRead,
      if (createdAt != null) 'createdAt': createdAt!.toIso8601String(),
    };
  }
}
