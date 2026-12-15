import 'package:dio/dio.dart';

import 'app_exception.dart';

/// Teknik Dio/sistem hatalarını kullanıcı dostu [AppException] türlerine dönüştürür.
/// Güvenlik gereği teknik stack trace, endpoint veya DB detayları gizlenir.
abstract final class ErrorMapper {
  static AppException fromDioException(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.transformTimeout:
        return const TimeoutException();
      case DioExceptionType.connectionError:
        return const NetworkException();
      case DioExceptionType.badResponse:
        return _fromStatusCode(error.response?.statusCode);
      case DioExceptionType.cancel:
        return const UnknownAppException(message: 'İstek iptal edildi.');
      case DioExceptionType.badCertificate:
      case DioExceptionType.unknown:
        return const UnknownAppException();
    }
  }

  static AppException _fromStatusCode(int? statusCode) {
    return switch (statusCode) {
      401 => const UnauthorizedException(),
      403 => const ForbiddenException(),
      404 => const NotFoundException(),
      != null when statusCode >= 500 => ServerException(statusCode: statusCode),
      _ => UnknownAppException(statusCode: statusCode),
    };
  }
}
