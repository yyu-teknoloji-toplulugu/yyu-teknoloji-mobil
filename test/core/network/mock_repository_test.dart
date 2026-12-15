import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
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
      expect(posts, hasLength(1));
      expect(posts.first.tags, hasLength(1));

      final announcements = await repository.getAnnouncements();
      expect(announcements, hasLength(1));
      expect(announcements.first.isPinned, isTrue);

      final notifications = await repository.getNotifications();
      expect(notifications, hasLength(1));
      expect(notifications.first.type?.value, 'EVENT');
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
}
