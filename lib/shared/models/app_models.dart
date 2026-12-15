import '../widgets/tech_visual_banner.dart';

enum EventRegistrationStatus { open, registered, attended }

class AnnouncementModel {
  const AnnouncementModel({
    required this.id,
    required this.tag,
    required this.title,
    required this.subtitle,
    required this.dateLabel,
    required this.ctaLabel,
    required this.targetRoute,
    required this.visualTheme,
    required this.iconKey,
  });

  final String id;
  final String tag;
  final String title;
  final String subtitle;
  final String dateLabel;
  final String ctaLabel;
  final String targetRoute;
  final TechVisualTheme visualTheme;
  final String iconKey;
}

class EventScheduleItem {
  const EventScheduleItem({required this.time, required this.title});

  final String time;
  final String title;
}

class EventModel {
  const EventModel({
    required this.id,
    required this.title,
    required this.category,
    required this.shortDescription,
    required this.description,
    required this.dateLabel,
    required this.timeLabel,
    required this.location,
    required this.locationDetail,
    required this.organizer,
    required this.speaker,
    required this.registeredCount,
    required this.quota,
    required this.status,
    required this.isPast,
    required this.visualTheme,
    required this.iconKey,
    required this.highlights,
    required this.schedule,
    this.qrToken,
    this.registeredAtLabel,
  });

  final String id;
  final String title;
  final String category;
  final String shortDescription;
  final String description;
  final String dateLabel;
  final String timeLabel;
  final String location;
  final String locationDetail;
  final String organizer;
  final String speaker;
  final int registeredCount;
  final int quota;
  final EventRegistrationStatus status;
  final bool isPast;
  final TechVisualTheme visualTheme;
  final String iconKey;
  final List<String> highlights;
  final List<EventScheduleItem> schedule;

  /// Yalnızca sunucu üretimi tahmin edilemez kriptografik token.
  final String? qrToken;
  final String? registeredAtLabel;

  int get remainingQuota => (quota - registeredCount).clamp(0, quota);
  double get fillRatio => quota == 0 ? 0 : (registeredCount / quota).clamp(0, 1);
  bool get isAlmostFull => !isPast && remainingQuota > 0 && remainingQuota <= 5;
  bool get isFull => remainingQuota == 0;
  bool get hasTicket =>
      (status == EventRegistrationStatus.registered ||
          status == EventRegistrationStatus.attended) &&
      qrToken != null;

  EventModel copyWith({
    int? registeredCount,
    EventRegistrationStatus? status,
    String? qrToken,
    bool clearQrToken = false,
    String? registeredAtLabel,
  }) {
    return EventModel(
      id: id,
      title: title,
      category: category,
      shortDescription: shortDescription,
      description: description,
      dateLabel: dateLabel,
      timeLabel: timeLabel,
      location: location,
      locationDetail: locationDetail,
      organizer: organizer,
      speaker: speaker,
      registeredCount: registeredCount ?? this.registeredCount,
      quota: quota,
      status: status ?? this.status,
      isPast: isPast,
      visualTheme: visualTheme,
      iconKey: iconKey,
      highlights: highlights,
      schedule: schedule,
      qrToken: clearQrToken ? null : (qrToken ?? this.qrToken),
      registeredAtLabel: registeredAtLabel ?? this.registeredAtLabel,
    );
  }
}

class BlogArticleModel {
  const BlogArticleModel({
    required this.slug,
    required this.title,
    required this.excerpt,
    required this.category,
    required this.contentType,
    required this.tags,
    required this.authorName,
    required this.authorRole,
    required this.publishedAtLabel,
    required this.readMinutes,
    required this.visualTheme,
    required this.iconKey,
    required this.markdownContent,
  });

  final String slug;
  final String title;
  final String excerpt;
  final String category;
  final String contentType; // 'Makale' | 'Haber'
  final List<String> tags;
  final String authorName;
  final String authorRole;
  final String publishedAtLabel;
  final int readMinutes;
  final TechVisualTheme visualTheme;
  final String iconKey;
  final String markdownContent;

  String get authorInitials {
    final parts = authorName.trim().split(RegExp(r'\s+'));
    if (parts.length >= 2) {
      return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
    }
    return authorName.substring(0, 1).toUpperCase();
  }
}

enum NotificationCategory { event, announcement, article, system }

class AppNotificationModel {
  const AppNotificationModel({
    required this.id,
    required this.title,
    required this.body,
    required this.timeAgo,
    required this.category,
    required this.isRead,
    this.targetRoute,
    this.actionLabel,
  });

  final String id;
  final String title;
  final String body;
  final String timeAgo;
  final NotificationCategory category;
  final bool isRead;
  final String? targetRoute;
  final String? actionLabel;

  AppNotificationModel copyWith({bool? isRead}) {
    return AppNotificationModel(
      id: id,
      title: title,
      body: body,
      timeAgo: timeAgo,
      category: category,
      isRead: isRead ?? this.isRead,
      targetRoute: targetRoute,
      actionLabel: actionLabel,
    );
  }
}

class MemberProfileModel {
  const MemberProfileModel({
    required this.fullName,
    required this.email,
    required this.studentNumber,
    required this.department,
    required this.gradeLabel,
    required this.faculty,
    required this.committee,
    required this.roleLabel,
    required this.memberSince,
    required this.membershipCode,
    required this.memberQrToken,
    required this.isActive,
  });

  final String fullName;
  final String email;
  final String studentNumber;
  final String department;
  final String gradeLabel;
  final String faculty;
  final String committee;
  final String roleLabel;
  final String memberSince;
  final String membershipCode;

  /// Kriptografik dijital kimlik QR token'ı (user_id içermez).
  final String memberQrToken;
  final bool isActive;

  String get initials {
    final parts = fullName.trim().split(RegExp(r'\s+'));
    if (parts.length >= 2) {
      return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
    }
    return fullName.substring(0, 1).toUpperCase();
  }
}
