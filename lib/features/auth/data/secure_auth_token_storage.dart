// ============================================================================
// DOSYA: lib/features/auth/data/secure_auth_token_storage.dart
// GÖREV: Issue #7 — Şifreli Token Depolama (flutter_secure_storage)
// ============================================================================
//
// ÖĞRENME NOTU (Neden flutter_secure_storage?):
// `SharedPreferences` verileri telefonda şifresiz bir dosyada saklar; cihaz
// ele geçirilirse token'lar okunabilir. `FlutterSecureStorage` ise Android'de
// Keystore, iOS'ta Keychain donanım/işletim sistemi şifrelemesini kullanır.
//
// NOT: Anahtar isimleri (`yyu_access_token`, `yyu_refresh_token`) çekirdek
// `SecureStorageService` (#6) standardıyla birebir aynıdır; böylece diğer
// modüller aynı oturumu sorunsuz okuyabilir ve `lib/core/storage/` altında
// dosya çakışması oluşmaz.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../domain/auth_repository.dart';

/// [AuthTokenStorage] sözleşmesinin `flutter_secure_storage` kullanan gerçek uygulaması.
class SecureAuthTokenStorage implements AuthTokenStorage {
  SecureAuthTokenStorage({FlutterSecureStorage? storage})
    : _storage =
          storage ??
          const FlutterSecureStorage(
            aOptions: AndroidOptions(),
            iOptions: IOSOptions(
              accessibility: KeychainAccessibility.first_unlock,
            ),
          );

  final FlutterSecureStorage _storage;

  // Çekirdek mimariyle uyumlu standart anahtar isimleri.
  static const String accessTokenKey = 'yyu_access_token';
  static const String refreshTokenKey = 'yyu_refresh_token';
  static const String onboardingSeenKey = 'yyu_has_seen_onboarding';

  @override
  Future<void> saveTokens(AuthTokens tokens) async {
    // `Future.wait` iki yazma işlemini aynı anda başlatıp ikisi de bitince tamamlanır.
    await Future.wait([
      _storage.write(key: accessTokenKey, value: tokens.accessToken),
      _storage.write(key: refreshTokenKey, value: tokens.refreshToken),
    ]);
  }

  @override
  Future<String?> readAccessToken() {
    return _storage.read(key: accessTokenKey);
  }

  @override
  Future<bool> hasActiveSession() async {
    final access = await _storage.read(key: accessTokenKey);
    final refresh = await _storage.read(key: refreshTokenKey);
    return (access != null && access.isNotEmpty) ||
        (refresh != null && refresh.isNotEmpty);
  }

  @override
  Future<bool> hasSeenOnboarding() async {
    final raw = await _storage.read(key: onboardingSeenKey);
    return raw == 'true';
  }

  @override
  Future<void> markOnboardingSeen() {
    return _storage.write(key: onboardingSeenKey, value: 'true');
  }

  @override
  Future<void> clearTokens() async {
    // Not: Oturum kapatıldığında yalnızca JWT token'ları silinir;
    // `onboardingSeenKey` korunur ki kullanıcı her çıkışta tekrar tanıtım görmesin.
    await Future.wait([
      _storage.delete(key: accessTokenKey),
      _storage.delete(key: refreshTokenKey),
    ]);
  }
}

/// Riverpod sağlayıcısı (Provider):
/// Uygulamanın istediği yerde güvenli kasaya erişmesini sağlar,
/// testlerde ise `overrideWithValue` ile sahte (bellek içi) kasayla değiştirilir.
final authTokenStorageProvider = Provider<AuthTokenStorage>((ref) {
  return SecureAuthTokenStorage();
});
