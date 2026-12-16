import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../shared/models/announcement_dto.dart';
import '../../shared/models/app_notification_dto.dart';
import '../../shared/models/auth_tokens_dto.dart';
import '../../shared/models/blog_post_dto.dart';
import '../../shared/models/event_dto.dart';
import '../../shared/models/event_registration_dto.dart';
import '../../shared/models/json_helpers.dart';
import '../../shared/models/paginated_response_dto.dart';
import '../../shared/models/user_dto.dart';
import '../config/env_config.dart';

/// `ENABLE_MOCK_API=true` olduğunda `assets/mock/*.json` dosyalarından
/// gerçek backend sözleşmesine uygun DTO verileri sağlayan repository.
class MockRepository {
  MockRepository({AssetBundle? bundle}) : _bundle = bundle ?? rootBundle;

  final AssetBundle _bundle;

  Future<dynamic> _loadEnvelopeData(String assetPath) async {
    final raw = await _bundle.loadString(assetPath);
    final decoded = jsonDecode(raw);
    if (decoded is Map<String, dynamic> && decoded.containsKey('data')) {
      return decoded['data'];
    }
    return decoded;
  }

  Future<PaginatedResponseDto<T>> _loadPaginated<T>(
    String assetPath,
    T Function(Map<String, dynamic> json) itemFromJson,
  ) async {
    final raw = await _bundle.loadString(assetPath);
    final decoded = JsonHelpers.asMapNullable(jsonDecode(raw));
    if (decoded == null) {
      throw FormatException('Mock $assetPath geçersiz.');
    }
    return PaginatedResponseDto.fromJson(decoded, itemFromJson);
  }

  Future<AuthTokensDto> login() async {
    final data = await _loadEnvelopeData('assets/mock/auth_login.json');
    final map = JsonHelpers.asMapNullable(data);
    if (map == null) {
      throw const FormatException('Mock auth_login.json geçersiz.');
    }
    return AuthTokensDto.fromJson(map);
  }

  Future<UserDto> getMe() async {
    final data = await _loadEnvelopeData('assets/mock/user_me.json');
    final map = JsonHelpers.asMapNullable(data);
    if (map == null) {
      throw const FormatException('Mock user_me.json geçersiz.');
    }
    return UserDto.fromJson(map);
  }

  Future<List<EventDto>> getEvents() async {
    final data = await _loadEnvelopeData('assets/mock/events.json');
    return JsonHelpers.parseList(data, EventDto.fromJson);
  }

  Future<PaginatedResponseDto<EventDto>> getEventsPaginated() {
    return _loadPaginated('assets/mock/events.json', EventDto.fromJson);
  }

  Future<List<EventRegistrationDto>> getMyRegistrations() async {
    final data =
        await _loadEnvelopeData('assets/mock/event_registrations.json');
    return JsonHelpers.parseList(data, EventRegistrationDto.fromJson);
  }

  Future<List<BlogPostDto>> getBlogPosts() async {
    final data = await _loadEnvelopeData('assets/mock/blog_posts.json');
    return JsonHelpers.parseList(data, BlogPostDto.fromJson);
  }

  Future<PaginatedResponseDto<BlogPostDto>> getBlogPostsPaginated() {
    return _loadPaginated('assets/mock/blog_posts.json', BlogPostDto.fromJson);
  }

  Future<List<AnnouncementDto>> getAnnouncements() async {
    final data = await _loadEnvelopeData('assets/mock/announcements.json');
    return JsonHelpers.parseList(data, AnnouncementDto.fromJson);
  }

  Future<PaginatedResponseDto<AnnouncementDto>> getAnnouncementsPaginated() {
    return _loadPaginated(
      'assets/mock/announcements.json',
      AnnouncementDto.fromJson,
    );
  }

  Future<List<AppNotificationDto>> getNotifications() async {
    final data = await _loadEnvelopeData('assets/mock/notifications.json');
    return JsonHelpers.parseList(data, AppNotificationDto.fromJson);
  }

  Future<PaginatedResponseDto<AppNotificationDto>> getNotificationsPaginated() {
    return _loadPaginated(
      'assets/mock/notifications.json',
      AppNotificationDto.fromJson,
    );
  }
}

/// Üretim ortamında (`APP_ENV=production` veya release build) mock modunun
/// yanlışlıkla etkinleşmesini engelleyen merkezi bayrak.
final useMockApiProvider = Provider<bool>((ref) {
  final config = ref.watch(envConfigProvider);
  return !kReleaseMode && !config.isProduction && config.enableMockApi;
});

final mockRepositoryProvider = Provider<MockRepository>((ref) {
  return MockRepository();
});
