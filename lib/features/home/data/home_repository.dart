// ============================================================================
// DOSYA: lib/features/home/data/home_repository.dart
// GÖREV: Issue #9 — Ana Akış (Home) Veri Sözleşmesi, Mock ve Dio İstemcisi
// ============================================================================

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/network/dio_client.dart';
import '../../../core/network/mock_repository.dart';
import '../../../shared/models/announcement_dto.dart';
import '../../../shared/models/app_notification_dto.dart';
import '../../../shared/models/event_dto.dart';
import '../../../shared/models/json_helpers.dart';

/// Ana Akış ekranının ihtiyaç duyduğu tüm özet veriler.
class HomeFeedData {
  const HomeFeedData({
    required this.announcements,
    required this.upcomingEvents,
    required this.unreadNotifications,
  });

  final List<AnnouncementDto> announcements;
  final List<EventDto> upcomingEvents;
  final int unreadNotifications;
}

/// Ana Akış veri sözleşmesi (Ekranlar doğrudan Dio/HTTP kullanmaz).
abstract interface class HomeRepository {
  Future<HomeFeedData> fetchHomeFeed();
}

class MockHomeRepository implements HomeRepository {
  const MockHomeRepository(this._mockRepository);

  final MockRepository _mockRepository;

  @override
  Future<HomeFeedData> fetchHomeFeed() async {
    final results = await Future.wait([
      _mockRepository.getAnnouncements(),
      _mockRepository.getEvents(),
      _mockRepository.getNotifications(),
    ]);

    final announcements = List<AnnouncementDto>.from(
      results[0] as List<AnnouncementDto>,
    )..sort((a, b) => (b.isPinned ? 1 : 0).compareTo(a.isPinned ? 1 : 0));

    final events = List<EventDto>.from(results[1] as List<EventDto>);
    final notifications = results[2] as List<AppNotificationDto>;
    final unread = notifications.where((n) => !n.isRead).length;

    return HomeFeedData(
      announcements: announcements,
      upcomingEvents: events,
      unreadNotifications: unread,
    );
  }
}

class RemoteHomeRepository implements HomeRepository {
  const RemoteHomeRepository(this._dioClient);

  final DioClient _dioClient;

  @override
  Future<HomeFeedData> fetchHomeFeed() async {
    try {
      final responses = await Future.wait([
        _dioClient.get<Map<String, dynamic>>('/announcements'),
        _dioClient.get<Map<String, dynamic>>('/events'),
        _dioClient.get<Map<String, dynamic>>('/me/notifications'),
      ]);

      final announcements = JsonHelpers.parseList(
        _extractList(responses[0].data),
        AnnouncementDto.fromJson,
      )..sort((a, b) => (b.isPinned ? 1 : 0).compareTo(a.isPinned ? 1 : 0));

      final events = JsonHelpers.parseList(
        _extractList(responses[1].data),
        EventDto.fromJson,
      );

      final notifications = JsonHelpers.parseList(
        _extractList(responses[2].data),
        AppNotificationDto.fromJson,
      );

      return HomeFeedData(
        announcements: announcements,
        upcomingEvents: events,
        unreadNotifications: notifications.where((n) => !n.isRead).length,
      );
    } on AppException {
      rethrow;
    } catch (_) {
      throw const UnknownAppException(
        message: 'Ana akış verileri yüklenemedi. Lütfen tekrar deneyin.',
      );
    }
  }

  dynamic _extractList(Map<String, dynamic>? body) {
    final data = body?['data'];
    if (data is Map<String, dynamic> && data['items'] is List) {
      return data['items'];
    }
    return data ?? const <dynamic>[];
  }
}

final homeRepositoryProvider = Provider<HomeRepository>((ref) {
  if (ref.watch(useMockApiProvider)) {
    return MockHomeRepository(ref.watch(mockRepositoryProvider));
  }
  return RemoteHomeRepository(ref.watch(dioClientProvider));
});
