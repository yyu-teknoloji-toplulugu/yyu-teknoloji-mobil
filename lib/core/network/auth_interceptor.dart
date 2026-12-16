import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../storage/secure_storage_service.dart';

/// İsteklere Bearer token ekleyen, 401 yanıtlarında tekil token refresh
/// yürüten ve refresh başarısızlığında oturumu kapatan Dio interceptor'ı.
class AuthInterceptor extends Interceptor {
  AuthInterceptor({
    required Dio dio,
    required SecureStorageService storageService,
    Dio? refreshDio,
    VoidCallback? onUnauthorized,
    bool useMockApi = false,
  }) : _dio = dio,
       // ignore: prefer_initializing_formals
       _storageService = storageService,
       _refreshDio =
           refreshDio ??
           Dio(
             BaseOptions(
               baseUrl: dio.options.baseUrl,
               connectTimeout: dio.options.connectTimeout,
               receiveTimeout: dio.options.receiveTimeout,
               sendTimeout: dio.options.sendTimeout,
               headers: const {
                 'Accept': 'application/json',
                 'Content-Type': 'application/json',
               },
             ),
           ),
       // ignore: prefer_initializing_formals
       _onUnauthorized = onUnauthorized,
       // ignore: prefer_initializing_formals
       _useMockApi = useMockApi;

  static const String _retryExtraKey = '_isAuthRetry';
  static const List<String> _publicPaths = [
    '/auth/login',
    '/auth/register',
    '/auth/refresh',
  ];

  final Dio _dio;
  final Dio _refreshDio;
  final SecureStorageService _storageService;
  final VoidCallback? _onUnauthorized;
  final bool _useMockApi;

  Completer<String?>? _refreshCompleter;

  bool _isPublicPath(String path) {
    return _publicPaths.any((p) => path.endsWith(p));
  }

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    if (!_isPublicPath(options.path)) {
      final accessToken = await _storageService.getAccessToken();
      if (accessToken != null && accessToken.isNotEmpty) {
        options.headers['Authorization'] = 'Bearer $accessToken';
      }
    }
    handler.next(options);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final statusCode = err.response?.statusCode;
    final requestOptions = err.requestOptions;

    if (statusCode != 401 || _useMockApi) {
      handler.next(err);
      return;
    }

    // Sonsuz döngü koruması: public/refresh endpoint'leri ve tekrar denenmiş istekler
    // ikinci kez refresh tetiklemez.
    if (_isPublicPath(requestOptions.path) ||
        requestOptions.extra[_retryExtraKey] == true) {
      if (requestOptions.path.endsWith('/auth/refresh') ||
          requestOptions.extra[_retryExtraKey] == true) {
        await _handleRefreshFailure();
      }
      handler.next(err);
      return;
    }

    final newAccessToken = await _refreshAccessToken();
    if (newAccessToken == null || newAccessToken.isEmpty) {
      handler.next(err);
      return;
    }

    try {
      final retryOptions = requestOptions.copyWith(
        headers: {
          ...requestOptions.headers,
          'Authorization': 'Bearer $newAccessToken',
        },
        extra: {...requestOptions.extra, _retryExtraKey: true},
      );
      final response = await _dio.fetch<dynamic>(retryOptions);
      handler.resolve(response);
    } on DioException catch (retryError) {
      handler.next(retryError);
    }
  }

  Future<String?> _refreshAccessToken() async {
    if (_refreshCompleter != null) {
      return _refreshCompleter!.future;
    }

    final completer = Completer<String?>();
    _refreshCompleter = completer;

    try {
      final refreshToken = await _storageService.getRefreshToken();
      if (refreshToken == null || refreshToken.isEmpty) {
        await _handleRefreshFailure();
        completer.complete(null);
        return null;
      }

      // Refresh isteği süresi dolmuş access token olmadan gönderilir.
      final response = await _refreshDio.post<dynamic>(
        '/auth/refresh',
        data: {'refreshToken': refreshToken},
      );

      final rawData = response.data;
      final payload =
          (rawData is Map<String, dynamic> && rawData['data'] is Map)
          ? Map<String, dynamic>.from(rawData['data'] as Map)
          : (rawData is Map<String, dynamic> ? rawData : null);

      final newAccessToken = payload?['accessToken'] as String?;
      final newRefreshToken = payload?['refreshToken'] as String?;

      if (newAccessToken == null ||
          newAccessToken.isEmpty ||
          newRefreshToken == null ||
          newRefreshToken.isEmpty) {
        await _handleRefreshFailure();
        completer.complete(null);
        return null;
      }

      await _storageService.saveTokens(
        accessToken: newAccessToken,
        refreshToken: newRefreshToken,
      );

      completer.complete(newAccessToken);
      return newAccessToken;
    } catch (_) {
      await _handleRefreshFailure();
      completer.complete(null);
      return null;
    } finally {
      _refreshCompleter = null;
    }
  }

  Future<void> _handleRefreshFailure() async {
    await _storageService.clearTokens();
    _onUnauthorized?.call();
  }
}
