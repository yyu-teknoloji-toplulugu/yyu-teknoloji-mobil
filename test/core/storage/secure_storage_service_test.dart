import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yyu_teknoloji_mobil/core/storage/secure_storage_service.dart';

class _FakeFlutterSecureStorage extends FlutterSecureStorage {
  _FakeFlutterSecureStorage() : super();

  final Map<String, String> _store = {};

  @override
  Future<void> write({
    required String key,
    required String? value,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) async {
    if (value == null) {
      _store.remove(key);
    } else {
      _store[key] = value;
    }
  }

  @override
  Future<String?> read({
    required String key,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) async {
    return _store[key];
  }

  @override
  Future<void> delete({
    required String key,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) async {
    _store.remove(key);
  }
}

void main() {
  late _FakeFlutterSecureStorage fakeStorage;
  late SecureStorageService service;

  setUp(() {
    fakeStorage = _FakeFlutterSecureStorage();
    service = SecureStorageService(storage: fakeStorage);
  });

  group('SecureStorageService', () {
    test('boş depolamada null ve hasTokens=false döner', () async {
      expect(await service.getAccessToken(), isNull);
      expect(await service.getRefreshToken(), isNull);
      expect(await service.hasTokens(), isFalse);
    });

    test('access ve refresh tokenları birlikte kaydeder ve okur', () async {
      await service.saveTokens(
        accessToken: 'access-123',
        refreshToken: 'refresh-456',
      );

      expect(await service.getAccessToken(), 'access-123');
      expect(await service.getRefreshToken(), 'refresh-456');
      expect(await service.hasTokens(), isTrue);
    });

    test('clearTokens ile her iki tokenı da siler', () async {
      await service.saveTokens(
        accessToken: 'access-123',
        refreshToken: 'refresh-456',
      );

      await service.clearTokens();

      expect(await service.getAccessToken(), isNull);
      expect(await service.getRefreshToken(), isNull);
      expect(await service.hasTokens(), isFalse);
    });

    test('eksik token durumunda hasTokens false döner', () async {
      await service.saveAccessToken('only-access');
      expect(await service.hasTokens(), isFalse);

      await service.clearTokens();
      await service.saveRefreshToken('only-refresh');
      expect(await service.hasTokens(), isFalse);
    });
  });
}
