// ============================================================================
// DOSYA: lib/features/auth/domain/auth_validators.dart
// GÖREV: Issue #7 — Giriş (Login) ve Kayıt (Register) Form Doğrulama Kuralları
// TASARIM REFERANSI: docs/design/CORE-SCREENS.md & COMPONENTS.md
// ============================================================================
//
// ÖĞRENME NOTU (Neden ayrı bir dosya?):
// Form kurallarını ekran (UI) kodunun içine gömmek yerine ayrı bir sınıfta
// tuttuğumuzda hem Login hem Register ekranında aynı kuralları tekrar yazmadan
// kullanırız, hem de birim testlerinde (unit test) ekran çizmeden hızlıca test ederiz.
//
// Flutter'daki `TextFormField(validator: ...)` şu mantıkla çalışır:
//   - Girdi DOĞRUYSA  -> `null` döndürür ("hata yok" demektir).
//   - Girdi HATALIYSA -> ekranda kırmızıyla görünecek hata mesajını (`String`) döndürür.

/// Kayıt ekranındaki `PasswordStrengthBar` (şifre güç çubuğu) için 3 seviye.
/// (Referans: docs/design/COMPONENTS.md Bölüm 3.3)
enum PasswordStrength {
  /// Şifre henüz yazılmadı.
  empty,

  /// 8 karakterden kısa veya tek tip karakter içeriyor -> Kırmızı (1 çubuk).
  weak,

  /// En az 8 karakter + hem harf hem rakam içeriyor -> Turuncu (2 çubuk).
  medium,

  /// En az 8 karakter + büyük/küçük harf + rakam + özel karakter/uzunluk -> Yeşil (3 çubuk).
  strong,
}

/// Giriş ve kayıt formlarındaki kullanıcı girdilerini denetleyen yardımcı sınıf.
/// `abstract final class` = bu sınıftan `AuthValidators()` diye nesne üretilemez,
/// yalnızca `AuthValidators.email(...)` gibi statik fonksiyonları çağrılır.
abstract final class AuthValidators {
  // E-posta formatını kontrol eden düzenli ifade (RegExp):
  // "kullanici@alanadi.uzanti" kalıbını arar.
  static final RegExp _emailRegex = RegExp(
    r'^[\w.+-]+@[a-zA-Z0-9-]+(\.[a-zA-Z0-9-]+)*\.[a-zA-Z]{2,}$',
  );

  // Sadece harf (Türkçe karakterler dahil), boşluk, nokta, tire ve kesme işareti.
  static final RegExp _nameRegex = RegExp(r"^[a-zA-ZçÇğĞıİöÖşŞüÜ\s'.-]+$");

  /// E-posta doğrulaması (Login ve Register ekranlarında ortak kullanılır).
  static String? email(String? value) {
    // `trim()` kullanıcının yanlışlıkla başta/sonda bıraktığı boşlukları temizler.
    final text = value?.trim() ?? '';
    if (text.isEmpty || text.length > 120 || !_emailRegex.hasMatch(text)) {
      return 'Lütfen geçerli bir e-posta adresi girin.';
    }
    return null;
  }

  /// Giriş (Login) ekranı parola doğrulaması.
  /// CORE-SCREENS.md Bölüm 4 kuralı: Boş olamaz ve en az 8 karakter olmalıdır.
  static String? loginPassword(String? value) {
    // Parolada `trim()` KULLANILMAZ; boşluk karakteri parolanın parçası olabilir.
    final text = value ?? '';
    if (text.length < 8) {
      return 'Parolanız en az 8 karakter olmalıdır.';
    }
    return null;
  }

  /// Kayıt (Register) ekranı parola doğrulaması.
  /// CORE-SCREENS.md Bölüm 5 kuralı: En az 8 karakter, en az 1 harf ve 1 rakam.
  static String? registerPassword(String? value) {
    final text = value ?? '';
    final hasLetter = RegExp(r'[A-Za-z]').hasMatch(text);
    final hasDigit = RegExp(r'\d').hasMatch(text);

    if (text.length < 8 || text.length > 64 || !hasLetter || !hasDigit) {
      return 'Parola en az 8 karakter olmalı, harf ve rakam içermelidir.';
    }
    return null;
  }

  /// Kayıt ekranı parola tekrarı doğrulaması.
  static String? confirmPassword(String? value, String originalPassword) {
    final text = value ?? '';
    if (text.isEmpty || text != originalPassword) {
      return 'Parolalar birbiriyle eşleşmiyor.';
    }
    return null;
  }

  /// Kayıt ekranı Ad Soyad doğrulaması.
  /// CORE-SCREENS.md Bölüm 5 kuralı: En az 3, en fazla 80 karakter.
  static String? fullName(String? value) {
    final text = value?.trim() ?? '';
    if (text.length < 3 || text.length > 80 || !_nameRegex.hasMatch(text)) {
      return 'Lütfen adınızı ve soyadınızı girin (en az 3 karakter).';
    }
    return null;
  }

  /// Opsiyonel Bölüm / Fakülte alanı doğrulaması (boş bırakılabilir, maks. 100 karakter).
  static String? department(String? value) {
    final text = value?.trim() ?? '';
    if (text.length > 100) {
      return 'Bölüm / fakülte bilgisi en fazla 100 karakter olabilir.';
    }
    return null;
  }

  /// Kayıt ekranındaki `PasswordStrengthBar` bileşeni için şifre gücünü hesaplar.
  static PasswordStrength evaluatePasswordStrength(String value) {
    if (value.isEmpty) return PasswordStrength.empty;

    final hasLower = RegExp(r'[a-z]').hasMatch(value);
    final hasUpper = RegExp(r'[A-Z]').hasMatch(value);
    final hasLetter = hasLower || hasUpper;
    final hasDigit = RegExp(r'\d').hasMatch(value);
    final hasSymbol = RegExp(r'[^A-Za-z0-9]').hasMatch(value);

    // 8 karakterden kısaysa veya hem harf hem rakam yoksa -> Zayıf
    if (value.length < 8 || !hasLetter || !hasDigit) {
      return PasswordStrength.weak;
    }

    // Hem büyük hem küçük harf + rakam + (sembol veya 10+ uzunluk) varsa -> Güçlü
    if (hasLower && hasUpper && (hasSymbol || value.length >= 10)) {
      return PasswordStrength.strong;
    }

    // En az 8 karakter + harf ve rakam varsa -> Orta güçte
    return PasswordStrength.medium;
  }
}
