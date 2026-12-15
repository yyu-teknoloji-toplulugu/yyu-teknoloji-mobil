/// Uygulama genelinde kullanılan temel hata sınıfı.
sealed class AppException implements Exception {
  const AppException({
    required this.message,
    this.statusCode,
  });

  /// Kullanıcıya gösterilebilecek güvenli hata mesajı.
  final String message;
  final int? statusCode;

  @override
  String toString() => 'AppException(statusCode: $statusCode, message: $message)';
}

class NetworkException extends AppException {
  const NetworkException({
    super.message = 'İnternet bağlantınızı kontrol edip tekrar deneyin.',
    super.statusCode,
  });
}

class TimeoutException extends AppException {
  const TimeoutException({
    super.message = 'Sunucu yanıt vermedi. Lütfen tekrar deneyin.',
    super.statusCode,
  });
}

class UnauthorizedException extends AppException {
  const UnauthorizedException({
    super.message = 'Oturumunuz sona erdi. Lütfen tekrar giriş yapın.',
    super.statusCode = 401,
  });
}

class ForbiddenException extends AppException {
  const ForbiddenException({
    super.message = 'Bu işlem için yetkiniz bulunmuyor.',
    super.statusCode = 403,
  });
}

class NotFoundException extends AppException {
  const NotFoundException({
    super.message = 'İstenen kayıt bulunamadı.',
    super.statusCode = 404,
  });
}

class ServerException extends AppException {
  const ServerException({
    super.message = 'Sunucu kaynaklı bir hata oluştu. Lütfen daha sonra deneyin.',
    super.statusCode,
  });
}

class UnknownAppException extends AppException {
  const UnknownAppException({
    super.message = 'Beklenmeyen bir hata oluştu.',
    super.statusCode,
  });
}
