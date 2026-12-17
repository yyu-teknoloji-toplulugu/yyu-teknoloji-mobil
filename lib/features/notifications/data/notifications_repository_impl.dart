import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/dio_client.dart';
import '../../../core/network/mock_repository.dart';
import '../../../shared/models/app_notification_dto.dart';
import '../../../shared/models/json_helpers.dart';
import '../domain/notifications_repository.dart';

/// Bildirim listesi, okundu işaretleme ve FCM token kayıt işlemlerini
/// merkezi [DioClient] veya [MockRepository] üzerinden sağlar.
class NotificationsRepositoryImpl implements NotificationsRepository {
  NotificationsRepositoryImpl({
    required this._dioClient,
    required this._mockRepository,
    required this._useMockApi,
  });

  final DioClient _dioClient;
  final MockRepository _mockRepository;
  final bool _useMockApi;

  /// Mock modda okundu işaretlenen bildirim kimliklerini oturum boyunca tutar.
  final Set<String> _mockReadIds = <String>{};

  @override
  Future<List<AppNotificationDto>> getNotifications() async {
    if (_useMockApi) {
      final items = await _mockRepository.getNotifications();
      return items.map((item) {
        if (!_mockReadIds.contains(item.id) || item.isRead) {
          return item;
        }
        return AppNotificationDto(
          id: item.id,
          title: item.title,
          body: item.body,
          type: item.type,
          targetId: item.targetId,
          isRead: true,
          readAt: DateTime.now().toUtc(),
          createdAt: item.createdAt,
        );
      }).toList();
    }

    final response = await _dioClient.get<dynamic>('/me/notifications');
    return JsonHelpers.parseList(
      _unwrapData(response.data),
      AppNotificationDto.fromJson,
    );
  }

  @override
  Future<void> markAsRead(String notificationId) async {
    if (_useMockApi) {
      _mockReadIds.add(notificationId);
      return;
    }

    await _dioClient.patch<dynamic>('/me/notifications/$notificationId/read');
  }

  @override
  Future<void> registerDeviceToken({
    required String token,
    required String platform,
  }) async {
    if (_useMockApi || token.trim().isEmpty) {
      return;
    }

    await _dioClient.post<dynamic>(
      '/me/device-tokens',
      data: {
        'token': token,
        'platform': platform,
      },
    );
  }

  @override
  Future<void> deactivateDeviceToken({
    required String token,
  }) async {
    if (_useMockApi || token.trim().isEmpty) {
      return;
    }

    await _dioClient.delete<dynamic>(
      '/me/device-tokens',
      data: {'token': token},
    );
  }

  dynamic _unwrapData(dynamic body) {
    if (body is Map<String, dynamic> && body.containsKey('data')) {
      return body['data'];
    }
    return body;
  }
}

final notificationsRepositoryProvider = Provider<NotificationsRepository>((ref) {
  return NotificationsRepositoryImpl(
    dioClient: ref.watch(dioClientProvider),
    mockRepository: ref.watch(mockRepositoryProvider),
    useMockApi: ref.watch(useMockApiProvider),
  );
});
