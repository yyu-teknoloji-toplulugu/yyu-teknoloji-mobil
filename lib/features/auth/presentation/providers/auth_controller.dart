// ============================================================================
// DOSYA: lib/features/auth/presentation/providers/auth_controller.dart
// GÖREV: Issue #7 — Riverpod Durum Yönetimi (Ekranların Beyni)
// ============================================================================
//
// ÖĞRENME NOTU (Riverpod Controller Ne İşe Yarar?):
// Ekran (Widget) sadece görüntü çizer ve kullanıcı butona bastığında
// `authControllerProvider.notifier.login(...)` çağırır.
// Bu sınıf ise:
//   1. `isLoading = true` yaparak butonda dönen yükleme halkasını (spinner) açar.
//   2. `AuthRepository` üzerinden giriş/kayıt isteğini çalıştırır.
//   3. Başarılıysa JWT token'ları şifreli kasaya (`AuthTokenStorage`) kaydeder.
//   4. Splash ekranı için ilk açılış / oturum durumuna göre gidilecek rotayı belirler.

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/auth_repository_impl.dart';
import '../../data/secure_auth_token_storage.dart';
import '../../domain/auth_repository.dart';

/// Splash ekranındaki kontrol sonrasında gidilecek hedef ekran (`CORE-SCREENS.md` Bölüm 1).
enum SplashDestination {
  /// Uygulama ilk kez açıldı ve aktif oturum yok -> `/onboarding`
  onboarding,

  /// Tanıtım daha önce görüldü ve aktif oturum yok -> `/login`
  login,

  /// Şifreli kasada geçerli JWT oturumu var -> `/home`
  home,
}

/// Auth ekranlarının anlık durumunu temsil eden değişmez (immutable) veri sınıfı.
class AuthState {
  const AuthState({this.isLoading = false, this.errorMessage});

  /// İstek devam ederken `true` olur; input'lar ve buton kilitlenir.
  final bool isLoading;

  /// Sunucu veya ağ hatası varsa form kartının üstündeki `AuthStatusBanner`'da gösterilir.
  final String? errorMessage;
}

/// Giriş, kayıt, oturum kontrolü ve çıkış işlemlerini yöneten Riverpod Notifier sınıfı.
class AuthController extends Notifier<AuthState> {
  @override
  AuthState build() => const AuthState();

  AuthRepository get _repository => ref.read(authRepositoryProvider);
  AuthTokenStorage get _storage => ref.read(authTokenStorageProvider);

  /// Ekranda daha önce kalmış hata mesajını temizler (ör. Login <-> Register geçişinde).
  void clearError() {
    if (state.errorMessage != null) {
      state = const AuthState();
    }
  }

  /// Kullanıcı giriş işlemini başlatır. Başarılıysa `true`, hata varsa `false` döner.
  Future<bool> login({required String email, required String password}) {
    return _authenticate(
      () => _repository.login(email: email.trim(), password: password),
    );
  }

  /// Yeni üye kayıt işlemini başlatır. Başarılıysa `true`, hata varsa `false` döner.
  Future<bool> register({
    required String fullName,
    required String email,
    required String password,
    String? department,
  }) {
    return _authenticate(
      () => _repository.register(
        fullName: fullName.trim(),
        email: email.trim(),
        password: password,
        department: department?.trim(),
      ),
    );
  }

  /// Splash ekranında hem JWT oturumunu hem de Onboarding durumunu kontrol eder.
  Future<SplashDestination> resolveSplashDestination() async {
    try {
      final hasSession = await _storage.hasActiveSession();
      if (hasSession) {
        return SplashDestination.home;
      }
      final seenOnboarding = await _storage.hasSeenOnboarding();
      return seenOnboarding
          ? SplashDestination.login
          : SplashDestination.onboarding;
    } catch (_) {
      return SplashDestination.login;
    }
  }

  /// Onboarding ekranında "Atla" veya "Başla" butonuna basıldığında çalışır.
  Future<void> completeOnboarding() async {
    try {
      await _storage.markOnboardingSeen();
    } catch (_) {
      // Depolama erişim kısıtı olsa bile kullanıcının girişe geçmesi engellenmez.
    }
  }

  /// Oturumu kapatır, FCM cihaz kaydını pasifleştirir ve kasadaki token'ları siler.
  Future<void> logout() async {
    await _repository.deactivateDeviceOnLogout();
    await _storage.clearTokens();
    state = const AuthState();
  }

  /// Giriş ve kayıt için ortak işlem akışı (tekrarı önler - Tek Sorumluluk ilkesi).
  Future<bool> _authenticate(Future<AuthTokens> Function() request) async {
    // Çift tıklamayı önlemek için zaten yükleniyorsa yeni istek atmayız.
    if (state.isLoading) return false;

    state = const AuthState(isLoading: true);
    try {
      final tokens = await request();
      await Future.wait([
        _storage.saveTokens(tokens),
        _storage.markOnboardingSeen(),
      ]);
      state = const AuthState();
      return true;
    } on AuthException catch (e) {
      state = AuthState(errorMessage: e.message);
      return false;
    } catch (_) {
      // GÜVENLİK: Beklenmeyen hatalarda stack trace asla kullanıcıya gösterilmez
      // ve parola/token konsola yazdırılmaz.
      state = const AuthState(
        errorMessage: 'Beklenmeyen bir sorun oluştu. Lütfen tekrar deneyin.',
      );
      return false;
    }
  }
}

/// Ekranların `ref.watch(authControllerProvider)` ile dinlediği sağlayıcı.
final authControllerProvider = NotifierProvider<AuthController, AuthState>(
  AuthController.new,
);
