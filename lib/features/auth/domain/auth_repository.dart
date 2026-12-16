// ============================================================================
// DOSYA: lib/features/auth/domain/auth_repository.dart
// GÖREV: Issue #7 — Kimlik Doğrulama (Auth) Sözleşmeleri (Domain Katmanı)
// ============================================================================
//
// ÖĞRENME NOTU (Sözleşme / Interface Nedir?):
// `.antigravityrules` gereği ekranlar doğrudan HTTP isteği (Dio) atamaz veya
// doğrudan depolama paketi çağıramaz. Bunun yerine ekranlarımız yalnızca bu
// dosyadaki "sözleşmeleri" (`abstract interface class`) tanır.
//
// Bu sayede:
// 1. Backend API henüz hazır değilken `MockAuthRepository` ile çalışırız.
// 2. Backend hazır olduğunda `ENABLE_MOCK_API=false` ile gerçek `DioClient`
//    sürümüne geçeriz ve ekran kodlarında TEK SATIR BİLE değişmez!

/// Başarılı giriş veya kayıt sonrasında sunucudan dönen JWT oturum anahtarları.
class AuthTokens {
  const AuthTokens({required this.accessToken, required this.refreshToken});

  /// API isteklerinde `Authorization: Bearer <token>` başlığına eklenen anahtar.
  final String accessToken;

  /// Erişim anahtarı süresi dolduğunda yenisini almak için kullanılan anahtar.
  final String refreshToken;
}

/// Kullanıcıya güvenle gösterilebilecek kimlik doğrulama hatası.
///
/// GÜVENLİK KURALI (`.antigravityrules` Bölüm 2):
/// Sunucudan gelen teknik detaylar (stack trace, SQL hatası, iç URL) asla
/// kullanıcıya gösterilmez. Yalnızca bu sınıftaki sade Türkçe mesaj gösterilir.
class AuthException implements Exception {
  const AuthException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// JWT token'larını ve ilk açılış (`hasSeenOnboarding`) durumunu işletim sisteminin
/// şifreli kasasında (Android Keystore / iOS Keychain) saklamak için sözleşme.
///
/// GÜVENLİK KURALI: Token'lar için `SharedPreferences` gibi düz metin depolama
/// KESİNLİKLE yasaktır.
abstract interface class AuthTokenStorage {
  /// Access ve Refresh token'ları güvenli kasaya yazar.
  Future<void> saveTokens(AuthTokens tokens);

  /// Kasada kayıtlı Access Token'ı okur (yoksa `null` döner).
  Future<String?> readAccessToken();

  /// Kasada geçerli bir oturum anahtarı olup olmadığını kontrol eder (Splash ekranı kullanır).
  Future<bool> hasActiveSession();

  /// Kullanıcının 3 slaytlık Onboarding tanıtım ekranını daha önce görüp görmediğini döndürür.
  Future<bool> hasSeenOnboarding();

  /// Onboarding tanıtım ekranı tamamlandığında veya atlandığında işaretler.
  Future<void> markOnboardingSeen();

  /// Çıkış yapıldığında veya oturum geçersiz olduğunda tüm token'ları siler.
  Future<void> clearTokens();
}

/// Giriş, kayıt ve sunucu oturum sonlandırma işlemlerini tanımlayan sözleşme.
abstract interface class AuthRepository {
  /// E-posta ve parola ile giriş yapar, başarılıysa [AuthTokens] döndürür.
  Future<AuthTokens> login({required String email, required String password});

  /// Yeni üye kaydı oluşturur, başarılıysa [AuthTokens] döndürür.
  Future<AuthTokens> register({
    required String fullName,
    required String email,
    required String password,
    String? department,
  });

  /// Çıkış yapılırken cihazın FCM push bildirim kaydını sunucuda pasifleştirir
  /// (`.antigravityrules` Bölüm 2 oturum yaşam döngüsü kuralı).
  Future<void> deactivateDeviceOnLogout();
}
