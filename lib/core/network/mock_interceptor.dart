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
    final responseData = _applyFiltersAndPagination(
      normalizedPath: normalizedPath,
      queryParameters: options.queryParameters,
      decoded: decoded,
    );

    handler.resolve(
      Response(
        requestOptions: options,
        statusCode: 200,
        data: responseData,
      ),
    );
  }

  dynamic _applyFiltersAndPagination({
    required String normalizedPath,
    required Map<String, dynamic> queryParameters,
    required dynamic decoded,
  }) {
    if (decoded is! Map<String, dynamic> || decoded['data'] is! List) {
      return decoded;
    }

    var items = List<dynamic>.from(decoded['data'] as List);
    final originalMeta = decoded['meta'] is Map
        ? Map<String, dynamic>.from(decoded['meta'] as Map)
        : <String, dynamic>{};

    if (normalizedPath == '/blog/posts') {
      final contentType = queryParameters['contentType']?.toString();
      if (contentType != null && contentType.isNotEmpty) {
        items = items
            .where(
              (item) =>
                  item is Map &&
                  item['contentType']?.toString().toUpperCase() ==
                      contentType.toUpperCase(),
            )
            .toList();
      }
    } else if (normalizedPath == '/me/notifications') {
      final unreadOnlyRaw = queryParameters['unreadOnly'];
      final unreadOnly =
          unreadOnlyRaw == true || unreadOnlyRaw?.toString() == 'true';
      if (unreadOnly) {
        items = items
            .where((item) => item is Map && item['isRead'] == false)
            .toList();
      }
    }

    final total = items.length;
    final page = int.tryParse(queryParameters['page']?.toString() ?? '') ??
        (originalMeta['page'] as num?)?.toInt() ??
        1;
    final limit = int.tryParse(queryParameters['limit']?.toString() ?? '') ??
        (originalMeta['limit'] as num?)?.toInt() ??
        20;

    final safePage = page < 1 ? 1 : page;
    final safeLimit = limit < 1 ? 20 : limit;
    final totalPages = total == 0 ? 1 : ((total + safeLimit - 1) ~/ safeLimit);
    final start = (safePage - 1) * safeLimit;
    final pagedItems = start >= total
        ? <dynamic>[]
        : items.sublist(start, (start + safeLimit).clamp(0, total));

    final updatedMeta = <String, dynamic>{
      ...originalMeta,
      'page': safePage,
      'limit': safeLimit,
      'total': total,
      'totalPages': totalPages,
    };

    return {
      ...decoded,
      'data': pagedItems,
      if (decoded.containsKey('meta') ||
          queryParameters.containsKey('page') ||
          queryParameters.containsKey('limit'))
        'meta': updatedMeta,
    };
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
