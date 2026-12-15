import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter/services.dart';

/// `ENABLE_MOCK_API=true` olduğunda gerçek ağ çağrısı yapmadan
/// `assets/mock/*.json` dosyalarından yanıt döndüren Dio interceptor'ı.
class MockInterceptor extends Interceptor {
  MockInterceptor({AssetBundle? bundle}) : _bundle = bundle ?? rootBundle;

  final AssetBundle _bundle;

  static const Map<String, String> _routeAssetMap = {
    'POST /auth/login': 'assets/mock/auth_login.json',
    'GET /auth/me': 'assets/mock/user_me.json',
    'GET /events': 'assets/mock/events.json',
    'GET /me/registrations': 'assets/mock/event_registrations.json',
    'GET /blog/posts': 'assets/mock/blog_posts.json',
    'GET /announcements': 'assets/mock/announcements.json',
    'GET /me/notifications': 'assets/mock/notifications.json',
  };

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final normalizedPath = _normalizePath(options.path);
    final routeKey = '${options.method.toUpperCase()} $normalizedPath';
    final assetPath = _routeAssetMap[routeKey];

    if (assetPath == null) {
      handler.reject(
        DioException(
          requestOptions: options,
          type: DioExceptionType.badResponse,
          response: Response(
            requestOptions: options,
            statusCode: 404,
            data: {'success': false, 'message': 'Mock endpoint bulunamadı.'},
          ),
        ),
      );
      return;
    }

    final raw = await _bundle.loadString(assetPath);
    final decoded = jsonDecode(raw);
    handler.resolve(
      Response(
        requestOptions: options,
        statusCode: 200,
        data: decoded,
      ),
    );
  }

  String _normalizePath(String path) {
    var result = path;
    if (result.startsWith('/api/v1')) {
      result = result.substring('/api/v1'.length);
    }
    if (!result.startsWith('/')) {
      result = '/$result';
    }
    return result;
  }
}
