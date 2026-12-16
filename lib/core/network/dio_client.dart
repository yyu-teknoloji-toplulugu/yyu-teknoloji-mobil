import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../config/env_config.dart';
import '../errors/error_mapper.dart';
import '../session/session_notifier.dart';
import '../storage/secure_storage_service.dart';
import 'auth_interceptor.dart';
import 'mock_interceptor.dart';
import 'mock_repository.dart';

/// Merkezi HTTP istemcisi.
/// Ekranlar doğrudan Dio kullanmaz; tüm ağ çağrıları bu sınıf ve repository
/// katmanı üzerinden geçer.
class DioClient {
  DioClient({
    required EnvConfig config,
    List<Interceptor> interceptors = const [],
    VoidCallback? onUnauthorized,
  }) : _dio = Dio(
          BaseOptions(
            baseUrl: config.apiBaseUrl,
            connectTimeout: config.apiTimeout,
            receiveTimeout: config.apiTimeout,
            sendTimeout: config.apiTimeout,
            headers: const {
              'Accept': 'application/json',
              'Content-Type': 'application/json',
            },
          ),
        ) {
    // #6 kapsamında AuthInterceptor ve MockInterceptor bu listeye eklenecektir.
    if (interceptors.isNotEmpty) {
      _dio.interceptors.addAll(interceptors);
    }

    // 401 Unauthorized durumunda oturum sonlandırma entegrasyon noktası.
    if (onUnauthorized != null) {
      _dio.interceptors.add(
        InterceptorsWrapper(
          onError: (error, handler) {
            if (error.response?.statusCode == 401) {
              onUnauthorized();
            }
            handler.next(error);
          },
        ),
      );
    }
  }

  final Dio _dio;

  /// Test veya özel interceptor ekleme durumları için salt okunur erişim.
  Dio get raw => _dio;

  Future<Response<T>> get<T>(
    String path, {
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) async {
    try {
      return await _dio.get<T>(
        path,
        queryParameters: queryParameters,
        options: options,
        cancelToken: cancelToken,
      );
    } on DioException catch (e) {
      throw ErrorMapper.fromDioException(e);
    }
  }

  Future<Response<T>> post<T>(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) async {
    try {
      return await _dio.post<T>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
        cancelToken: cancelToken,
      );
    } on DioException catch (e) {
      throw ErrorMapper.fromDioException(e);
    }
  }

  Future<Response<T>> put<T>(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) async {
    try {
      return await _dio.put<T>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
        cancelToken: cancelToken,
      );
    } on DioException catch (e) {
      throw ErrorMapper.fromDioException(e);
    }
  }

  Future<Response<T>> patch<T>(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) async {
    try {
      return await _dio.patch<T>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
        cancelToken: cancelToken,
      );
    } on DioException catch (e) {
      throw ErrorMapper.fromDioException(e);
    }
  }

  Future<Response<T>> delete<T>(
    String path, {
    Object? data,
    Map<String, dynamic>? queryParameters,
    Options? options,
    CancelToken? cancelToken,
  }) async {
    try {
      return await _dio.delete<T>(
        path,
        data: data,
        queryParameters: queryParameters,
        options: options,
        cancelToken: cancelToken,
      );
    } on DioException catch (e) {
      throw ErrorMapper.fromDioException(e);
    }
  }
}

/// #6 kapsamında AuthInterceptor / MockInterceptor eklenecek merkezi liste.
final dioInterceptorsProvider = Provider<List<Interceptor>>((ref) {
  final useMock = ref.watch(useMockApiProvider);
  if (useMock) {
    return [MockInterceptor()];
  }
  return const [];
});

/// 401 Unauthorized durumunda oturum sonlandırma callback entegrasyon noktası.
final dioOnUnauthorizedProvider = Provider<VoidCallback?>((ref) {
  return () {
    ref.read(sessionProvider.notifier).logout();
  };
});

final dioClientProvider = Provider<DioClient>((ref) {
  final config = ref.watch(envConfigProvider);
  final interceptors = ref.watch(dioInterceptorsProvider);
  final onUnauthorized = ref.watch(dioOnUnauthorizedProvider);
  final useMock = ref.watch(useMockApiProvider);
  final storageService = ref.watch(secureStorageServiceProvider);

  final client = DioClient(
    config: config,
    interceptors: interceptors,
    onUnauthorized: onUnauthorized,
  );

  if (!useMock) {
    client.raw.interceptors.insert(
      0,
      AuthInterceptor(
        dio: client.raw,
        storageService: storageService,
        onUnauthorized: onUnauthorized,
        useMockApi: useMock,
      ),
    );
  }

  return client;
});
