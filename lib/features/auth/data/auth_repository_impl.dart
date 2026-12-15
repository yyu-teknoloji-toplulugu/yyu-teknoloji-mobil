// ============================================================================
// DOSYA: lib/features/auth/data/auth_repository_impl.dart
// GÖREV: Issue #7 — Sözleşme Öncelikli (Mock + Merkezi DioClient) Veri Katmanı
// ============================================================================
//
// ÖĞRENME NOTU (Contract-First Nasıl Çalışır?):
// `.env` dosyasındaki `ENABLE_MOCK_API` bayrağına bakarız:
//   - `ENABLE_MOCK_API=true`  -> `MockAuthRepository` devreye girer (Backend beklenmez).
//   - `ENABLE_MOCK_API=false` -> `RemoteAuthRepository` merkezi `DioClient` üzerinden
//                                gerçek NestJS API'ye (`/auth/login`, `/auth/register`) gider.

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config/env_config.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/network/dio_client.dart';
import '../domain/auth_repository.dart';

/// Backend hazır olana kadar geliştirme ve testlerde kullanılan sahte (Mock) depo.
///
/// Test senaryoları:
/// - Parola olarak `WrongPass123` girilirse -> 401 hatalı giriş senaryosunu simüle eder.
/// - Kayıtta `mevcut@yyu.edu.tr` girilirse -> E-posta zaten kayıtlı senaryosunu simüle eder.
class MockAuthRepository implements AuthRepository {
  MockAuthRepository({this.simulatedDelay = const Duration(milliseconds: 650)});

  /// Gerçek ağ gecikmesini (loading spinner görünümünü) simüle etmek için bekleme süresi.
  final Duration simulatedDelay;

  @override
  Future<AuthTokens> login({
    required String email,
    required String password,
  }) async {
    await Future<void>.delayed(simulatedDelay);

    if (password == 'WrongPass123') {
      throw const AuthException(
        'E-posta veya parola hatalı. Bilgilerinizi kontrol edin.',
      );
    }

    return const AuthTokens(
      accessToken: 'mock.access.jwt.token',
      refreshToken: 'mock.refresh.jwt.token',
    );
  }

  @override
  Future<AuthTokens> register({
    required String fullName,
    required String email,
    required String password,
    String? department,
  }) async {
    await Future<void>.delayed(simulatedDelay);

    if (email.trim().toLowerCase() == 'mevcut@yyu.edu.tr') {
      throw const AuthException(
        'Bu e-posta adresiyle zaten bir hesap bulunuyor.',
      );
    }

    return const AuthTokens(
      accessToken: 'mock.access.jwt.token',
      refreshToken: 'mock.refresh.jwt.token',
    );
  }

  @override
  Future<void> deactivateDeviceOnLogout() async {}
}

/// Gerçek Backend API (`yyu-teknoloji-web/apps/api`) hazır olduğunda
/// merkezi [DioClient] üzerinden çalışan gerçek veri deposu.
class RemoteAuthRepository implements AuthRepository {
  const RemoteAuthRepository(this._dioClient);

  final DioClient _dioClient;

  @override
  Future<AuthTokens> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _dioClient.post<Map<String, dynamic>>(
        '/auth/login',
        data: <String, dynamic>{
          'email': email.trim().toLowerCase(),
          'password': password,
        },
      );
      return _extractTokens(response.data);
    } on UnauthorizedException {
      // 401 yanıtında kullanıcıya sade ve anlaşılır mesaj gösterilir.
      throw const AuthException(
        'E-posta veya parola hatalı. Bilgilerinizi kontrol edin.',
      );
    } on NetworkException {
      throw const AuthException(
        'Bağlantı kurulamadı. İnternet bağlantınızı kontrol edin.',
      );
    } on TimeoutException {
      throw const AuthException(
        'Bağlantı kurulamadı. İnternet bağlantınızı kontrol edin.',
      );
    } on AppException catch (e) {
      throw AuthException(e.message);
    }
  }

  @override
  Future<AuthTokens> register({
    required String fullName,
    required String email,
    required String password,
    String? department,
  }) async {
    try {
      final trimmedDepartment = department?.trim() ?? '';
      final response = await _dioClient.post<Map<String, dynamic>>(
        '/auth/register',
        data: <String, dynamic>{
          'fullName': fullName.trim(),
          'email': email.trim().toLowerCase(),
          'password': password,
          if (trimmedDepartment.isNotEmpty) 'department': trimmedDepartment,
        },
      );
      return _extractTokens(response.data);
    } on NetworkException {
      throw const AuthException(
        'Bağlantı kurulamadı. İnternet bağlantınızı kontrol edin.',
      );
    } on TimeoutException {
      throw const AuthException(
        'Bağlantı kurulamadı. İnternet bağlantınızı kontrol edin.',
      );
    } on AppException catch (e) {
      throw AuthException(e.message);
    }
  }

  @override
  Future<void> deactivateDeviceOnLogout() async {
    try {
      // `.antigravityrules` Bölüm 2: Çıkış yapıldığında cihaz FCM push token'ı
      // sunucudan pasifleştirilir. Ağ kesik olsa bile yerel çıkış engellenmez.
      await _dioClient.delete<void>('/me/device-tokens');
    } catch (_) {
      // Güvenli sessiz geri dönüş: Yerel token silme işlemi her koşulda tamamlanır.
    }
  }

  /// Ortak API yanıt zarfından (`{ "success": true, "data": { ... } }`) token'ları ayıklar.
  AuthTokens _extractTokens(Map<String, dynamic>? body) {
    final envelopeData = body?['data'];
    final payload = envelopeData is Map<String, dynamic> ? envelopeData : body;

    final accessToken = payload?['accessToken'];
    final refreshToken = payload?['refreshToken'];

    if (accessToken is String &&
        accessToken.isNotEmpty &&
        refreshToken is String &&
        refreshToken.isNotEmpty) {
      return AuthTokens(accessToken: accessToken, refreshToken: refreshToken);
    }

    // Teknik JSON hatasını son kullanıcıya yansıtmayız (Güvenlik kuralı).
    throw const AuthException(
      'Oturum bilgileri doğrulanamadı. Lütfen tekrar deneyin.',
    );
  }
}

/// Ortam ayarına (`ENABLE_MOCK_API`) göre uygun depoyu otomatik seçen Riverpod sağlayıcısı.
final authRepositoryProvider = Provider<AuthRepository>((ref) {
  final env = ref.watch(envConfigProvider);
  if (env.enableMockApi) {
    return MockAuthRepository();
  }
  return RemoteAuthRepository(ref.watch(dioClientProvider));
});
