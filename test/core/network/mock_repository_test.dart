import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yyu_teknoloji_mobil/core/network/mock_interceptor.dart';
import 'package:yyu_teknoloji_mobil/core/network/mock_repository.dart';

class _DiskAssetBundle extends CachingAssetBundle {
  @override
  Future<ByteData> load(String key) async {
    final bytes = await File(key).readAsBytes();
    return ByteData.sublistView(bytes);
  }

  @override
  Future<String> loadString(String key, {bool cache = true}) async {
    return File(key).readAsString();
  }
}

void main() {
  late MockRepository repository;

  setUp(() {
    repository = MockRepository(bundle: _DiskAssetBundle());
  });

  group('MockRepository', () {
    test('tüm mock JSON dosyalarını ilgili DTO modellerine parse eder', () async {
      final tokens = await repository.login();
      expect(tokens.accessToken, isNotEmpty);
      expect(tokens.refreshToken, isNotEmpty);
      expect(tokens.user.id, 'usr_mock_1');

      final me = await repository.getMe();
      expect(me.department, 'Bilgisayar Mühendisliği');

      final events = await repository.getEvents();
      expect(events, hasLength(1));
      expect(events.first.count?.registrations, 34);

      final registrations = await repository.getMyRegistrations();
      expect(registrations, hasLength(1));
      expect(registrations.first.event?.title, isNotEmpty);

      final posts = await repository.getBlogPosts();
      expect(posts, hasLength(2));
      expect(posts.first.tags, hasLength(1));
      expect(posts.first.contentType?.value, 'TECHNICAL_ARTICLE');

      final paginatedPosts = await repository.getBlogPostsPaginated();
      expect(paginatedPosts.meta.total, 2);

      final announcements = await repository.getAnnouncements();
      expect(announcements, hasLength(1));
      expect(announcements.first.isPinned, isTrue);

      final notifications = await repository.getNotifications();
      expect(notifications, hasLength(2));
      expect(notifications.first.type?.value, 'EVENT');

      final paginatedNotifications =
          await repository.getNotificationsPaginated();
      expect(paginatedNotifications.meta.unreadCount, 1);
    });

    test('useMockApiProvider ENABLE_MOCK_API ve APP_ENV ayarına göre geçiş yapar', () {
      dotenv.loadFromString(
        envString: '''
APP_ENV=development
API_BASE_URL=http://10.0.2.2:3001/api/v1
ENABLE_MOCK_API=true
API_TIMEOUT_MS=15000
''',
      );
      final devContainer = ProviderContainer();
      addTearDown(devContainer.dispose);
      expect(devContainer.read(useMockApiProvider), isTrue);

      dotenv.loadFromString(
        envString: '''
APP_ENV=development
API_BASE_URL=http://10.0.2.2:3001/api/v1
ENABLE_MOCK_API=false
API_TIMEOUT_MS=15000
''',
      );
      final realContainer = ProviderContainer();
      addTearDown(realContainer.dispose);
      expect(realContainer.read(useMockApiProvider), isFalse);

      dotenv.loadFromString(
        envString: '''
APP_ENV=production
API_BASE_URL=https://api.example.com/api/v1
ENABLE_MOCK_API=true
API_TIMEOUT_MS=15000
''',
      );
      final prodContainer = ProviderContainer();
      addTearDown(prodContainer.dispose);
      expect(prodContainer.read(useMockApiProvider), isFalse);
    });
  });

  // jsonDecode uyarısını önlemek için basit kontrol
  test('assets/mock/auth_login.json geçerli JSON formatındadır', () async {
    final raw = await File('assets/mock/auth_login.json').readAsString();
    expect(jsonDecode(raw), isA<Map<String, dynamic>>());
  });

  group('MockInterceptor', () {
    late Dio dio;

    setUp(() {
      dio = Dio(BaseOptions(baseUrl: 'https://api.example.com/api/v1'));
      dio.interceptors.add(MockInterceptor(bundle: _DiskAssetBundle()));
    });

    test('tanımlı endpointlerde 200 ve yanlış endpointte 404 döner', () async {
      final eventsRes = await dio.get<dynamic>('/events');
      expect(eventsRes.statusCode, 200);

      final meRes = await dio.get<dynamic>('/api/v1/auth/me');
      expect(meRes.statusCode, 200);

      await expectLater(
        dio.get<dynamic>('/unknown/endpoint'),
        throwsA(
          isA<DioException>().having(
            (e) => e.response?.statusCode,
            'statusCode',
            404,
          ),
        ),
      );
    });

    test('blog contentType filtresi ve sayfalama meta bilgilerini korur',
        () async {
      final filtered = await dio.get<dynamic>(
        '/blog/posts',
        queryParameters: {'contentType': 'NEWS'},
      );
      final data = filtered.data as Map<String, dynamic>;
      final items = data['data'] as List<dynamic>;
      final meta = data['meta'] as Map<String, dynamic>;

      expect(items, hasLength(1));
      expect((items.first as Map)['contentType'], 'NEWS');
      expect(meta['total'], 1);

      final paged = await dio.get<dynamic>(
        '/blog/posts',
        queryParameters: {'page': 2, 'limit': 1},
      );
      final pagedData = paged.data as Map<String, dynamic>;
      expect(pagedData['data'], hasLength(1));
      expect((pagedData['meta'] as Map)['page'], 2);
      expect((pagedData['meta'] as Map)['totalPages'], 2);
    });

    test('notifications unreadOnly filtresi ve unreadCount metasını korur',
        () async {
      final res = await dio.get<dynamic>(
        '/me/notifications',
        queryParameters: {'unreadOnly': 'true'},
      );
      final data = res.data as Map<String, dynamic>;
      final items = data['data'] as List<dynamic>;
      final meta = data['meta'] as Map<String, dynamic>;

      expect(items, hasLength(1));
      expect((items.first as Map)['isRead'], isFalse);
      expect(meta['unreadCount'], 1);
    });
  });
}
