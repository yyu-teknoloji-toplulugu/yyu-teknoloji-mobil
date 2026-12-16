import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yyu_teknoloji_mobil/core/network/auth_interceptor.dart';
import 'package:yyu_teknoloji_mobil/core/storage/secure_storage_service.dart';

class _InMemorySecureStorage extends FlutterSecureStorage {
  _InMemorySecureStorage() : super();
  final Map<String, String> _data = {};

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
      _data.remove(key);
    } else {
      _data[key] = value;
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
  }) async =>
      _data[key];

  @override
  Future<void> delete({
    required String key,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) async =>
      _data.remove(key);
}

class _FakeHttpAdapter implements HttpClientAdapter {
  _FakeHttpAdapter(this.onFetch);

  final Future<ResponseBody> Function(RequestOptions options) onFetch;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<List<int>>? requestStream,
    Future<void>? cancelFuture,
  ) {
    return onFetch(options);
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  late SecureStorageService storageService;
  late Dio dio;
  late Dio refreshDio;
  late bool unauthorizedCalled;

  setUp(() async {
    storageService = SecureStorageService(storage: _InMemorySecureStorage());
    await storageService.saveTokens(
      accessToken: 'old-access',
      refreshToken: 'old-refresh',
    );
    unauthorizedCalled = false;
    dio = Dio(BaseOptions(baseUrl: 'https://api.example.com/api/v1'));
    refreshDio = Dio(BaseOptions(baseUrl: 'https://api.example.com/api/v1'));
  });

  test('Bearer token ekler, public endpointlere eklemez', () async {
    String? capturedAuthHeader;
    String? loginAuthHeader;

    dio.httpClientAdapter = _FakeHttpAdapter((options) async {
      if (options.path.endsWith('/auth/login')) {
        loginAuthHeader = options.headers['Authorization'] as String?;
      } else {
        capturedAuthHeader = options.headers['Authorization'] as String?;
      }
      return ResponseBody.fromString('{"ok":true}', 200);
    });

    dio.interceptors.add(
      AuthInterceptor(
        dio: dio,
        refreshDio: refreshDio,
        storageService: storageService,
      ),
    );

    await dio.get<dynamic>('/events');
    await dio.post<dynamic>('/auth/login');

    expect(capturedAuthHeader, 'Bearer old-access');
    expect(loginAuthHeader, isNull);
  });

  test('401 sonrası tekil refresh yapar, tokenları saklar ve isteği yineler',
      () async {
    var refreshCallCount = 0;

    refreshDio.httpClientAdapter = _FakeHttpAdapter((options) async {
      refreshCallCount++;
      expect(options.headers['Authorization'], isNull);
      return ResponseBody.fromString(
        '{"data":{"accessToken":"new-access","refreshToken":"new-refresh"}}',
        200,
        headers: {
          Headers.contentTypeHeader: ['application/json'],
        },
      );
    });

    dio.httpClientAdapter = _FakeHttpAdapter((options) async {
      if (options.headers['Authorization'] == 'Bearer old-access') {
        return ResponseBody.fromString('{"message":"Unauthorized"}', 401);
      }
      return ResponseBody.fromString(
        '{"data":"ok"}',
        200,
        headers: {
          Headers.contentTypeHeader: ['application/json'],
        },
      );
    });

    dio.interceptors.add(
      AuthInterceptor(
        dio: dio,
        refreshDio: refreshDio,
        storageService: storageService,
        onUnauthorized: () => unauthorizedCalled = true,
      ),
    );

    final response = await dio.get<dynamic>('/auth/me');

    expect(response.statusCode, 200);
    expect(refreshCallCount, 1);
    expect(await storageService.getAccessToken(), 'new-access');
    expect(await storageService.getRefreshToken(), 'new-refresh');
    expect(unauthorizedCalled, isFalse);
  });

  test('eşzamanlı 401 yanıtlarında yalnızca tek refresh yapılır', () async {
    var refreshCallCount = 0;

    refreshDio.httpClientAdapter = _FakeHttpAdapter((options) async {
      refreshCallCount++;
      await Future<void>.delayed(const Duration(milliseconds: 30));
      return ResponseBody.fromString(
        '{"data":{"accessToken":"new-access","refreshToken":"new-refresh"}}',
        200,
        headers: {
          Headers.contentTypeHeader: ['application/json'],
        },
      );
    });

    dio.httpClientAdapter = _FakeHttpAdapter((options) async {
      if (options.headers['Authorization'] == 'Bearer old-access') {
        return ResponseBody.fromString('{"message":"Unauthorized"}', 401);
      }
      return ResponseBody.fromString('{"ok":true}', 200);
    });

    dio.interceptors.add(
      AuthInterceptor(
        dio: dio,
        refreshDio: refreshDio,
        storageService: storageService,
      ),
    );

    final results = await Future.wait([
      dio.get<dynamic>('/events'),
      dio.get<dynamic>('/announcements'),
      dio.get<dynamic>('/notifications'),
    ]);

    expect(results.every((r) => r.statusCode == 200), isTrue);
    expect(refreshCallCount, 1);
  });

  test('refresh başarısız olursa tokenları siler ve onUnauthorized çağırır',
      () async {
    refreshDio.httpClientAdapter = _FakeHttpAdapter((options) async {
      return ResponseBody.fromString('{"message":"Invalid refresh"}', 401);
    });

    dio.httpClientAdapter = _FakeHttpAdapter((options) async {
      return ResponseBody.fromString('{"message":"Unauthorized"}', 401);
    });

    dio.interceptors.add(
      AuthInterceptor(
        dio: dio,
        refreshDio: refreshDio,
        storageService: storageService,
        onUnauthorized: () => unauthorizedCalled = true,
      ),
    );

    await expectLater(
      dio.get<dynamic>('/auth/me'),
      throwsA(isA<DioException>()),
    );

    expect(unauthorizedCalled, isTrue);
    expect(await storageService.hasTokens(), isFalse);
  });

  test('refresh endpointinin kendisi 401 dönerse sonsuz döngüye girmez',
      () async {
    var refreshEndpointHits = 0;

    dio.httpClientAdapter = _FakeHttpAdapter((options) async {
      refreshEndpointHits++;
      return ResponseBody.fromString('{"message":"Unauthorized"}', 401);
    });

    dio.interceptors.add(
      AuthInterceptor(
        dio: dio,
        refreshDio: refreshDio,
        storageService: storageService,
        onUnauthorized: () => unauthorizedCalled = true,
      ),
    );

    await expectLater(
      dio.post<dynamic>('/auth/refresh', data: {'refreshToken': 'old-refresh'}),
      throwsA(isA<DioException>()),
    );

    expect(refreshEndpointHits, 1);
    expect(unauthorizedCalled, isTrue);
    expect(await storageService.hasTokens(), isFalse);
  });

  test('login 401 dönerse mevcut oturumu silmez ve refresh tetiklemez',
      () async {
    var refreshCallCount = 0;

    refreshDio.httpClientAdapter = _FakeHttpAdapter((options) async {
      refreshCallCount++;
      return ResponseBody.fromString('{}', 200);
    });

    dio.httpClientAdapter = _FakeHttpAdapter((options) async {
      return ResponseBody.fromString('{"message":"Invalid credentials"}', 401);
    });

    dio.interceptors.add(
      AuthInterceptor(
        dio: dio,
        refreshDio: refreshDio,
        storageService: storageService,
        onUnauthorized: () => unauthorizedCalled = true,
      ),
    );

    await expectLater(
      dio.post<dynamic>('/auth/login', data: {'email': 'a@b.c'}),
      throwsA(isA<DioException>()),
    );

    expect(refreshCallCount, 0);
    expect(unauthorizedCalled, isFalse);
    expect(await storageService.hasTokens(), isTrue);
  });

  test('retry sonrası tekrar 401 gelirse sonsuz döngüye girmeden oturumu kapatır',
      () async {
    var refreshCallCount = 0;

    refreshDio.httpClientAdapter = _FakeHttpAdapter((options) async {
      refreshCallCount++;
      return ResponseBody.fromString(
        '{"data":{"accessToken":"new-access","refreshToken":"new-refresh"}}',
        200,
        headers: {
          Headers.contentTypeHeader: ['application/json'],
        },
      );
    });

    dio.httpClientAdapter = _FakeHttpAdapter((options) async {
      return ResponseBody.fromString('{"message":"Still unauthorized"}', 401);
    });

    dio.interceptors.add(
      AuthInterceptor(
        dio: dio,
        refreshDio: refreshDio,
        storageService: storageService,
        onUnauthorized: () => unauthorizedCalled = true,
      ),
    );

    await expectLater(
      dio.get<dynamic>('/auth/me'),
      throwsA(isA<DioException>()),
    );

    expect(refreshCallCount, 1);
    expect(unauthorizedCalled, isTrue);
    expect(await storageService.hasTokens(), isFalse);
  });
}
