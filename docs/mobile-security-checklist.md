# YYÜ Teknoloji Mobil (Flutter) — Güvenlik ve QA Kontrol Listesi

Bu doküman, `yyu-teknoloji-mobil` deposunda **Siber Güvenlik & QA Tek Yetkilisi (`@barissomeroglu10`)** tarafından uygulanan zorunlu güvenlik standartlarını ve Sprint 1 denetim sonuçlarını içerir (Issue `#3`).

---

## 1. Oturum, Token ve Güvenli Depolama (Keychain / Keystore)
- [x] **Düz Metin Depolama Yasağı:** JWT Access/Refresh token'ları `SharedPreferences`, `Hive` (şifresiz) veya yerel dosyalarda saklanamaz.
- [x] **OS Seviyesinde Şifreleme:** Tüm oturum anahtarları yalnızca [`SecureStorageService`](../lib/core/storage/secure_storage_service.dart) (`flutter_secure_storage` — Android Keystore / iOS Keychain `first_unlock`) üzerinden yönetilir.
- [x] **401 Token Refresh & Oturum Düşürme:** [`AuthInterceptor`](../lib/core/network/auth_interceptor.dart) `Completer` ile eşzamanlı `401` isteklerinde tekil refresh uygular; `_retryExtraKey` ile sonsuz döngüyü engeller ve refresh başarısızlığında `clearTokens()` + `logout()` çağırır.
- [x] **Güvenli Çıkış:** Çıkış yapıldığında yerel token'lar tamamen silinir ve cihaz FCM token'ı sunucudan pasifleştirilir (`DELETE /api/v1/me/device-tokens`).

## 2. Ortam Değişkenleri, İmza ve Ağ Güvenliği (SSL / HTTPS)
- [x] **Hardcoded Secret Yasağı:** API URL'leri, Firebase yapılandırmaları (`google-services.json`, `GoogleService-Info.plist`), `firebase_options.dart`, `key.properties` ve imza anahtarları (`*.jks`, `*.p12`, `*.keystore`) `.gitignore` ile dışlanmıştır.
- [x] **Production Güvenlik Kilidi:** [`EnvConfig`](../lib/core/config/env_config.dart) `production` ortamında `enableMockApi=false` ve `https://` zorunluluğunu (`validate()`) uygular.
- [x] **Android Release İmza Kapısı:** `REQUIRE_RELEASE_SIGNING` ile `prod` release derlemelerinde PKCS12 imza yapılandırması olmadan build alınması engellenir.
- [x] **CI Secret Guard:** [`.github/workflows/flutter-ci.yml`](../.github/workflows/flutter-ci.yml) her PR'da yasaklı gizli dosyaların Git'te takip edilmediğini otomatik doğrular.

## 3. İstemci Tarafı Doğrulama ve Hata Maskeleme
- [x] **Form Doğrulama:** [`AuthValidators`](../lib/features/auth/domain/auth_validators.dart) tüm giriş/kayıt alanlarında format, uzunluk, şifre gücü ve KVKK onay kontrolü uygular.
- [x] **Güvenli Hata Yönetimi:** [`ErrorMapper`](../lib/core/errors/error_mapper.dart) teknik Dio/stack trace ve iç endpoint detaylarını gizleyerek kullanıcı dostu `AppException` mesajları üretir.
- [x] **Loglama Yasağı:** `print()` / `debugPrint()` ile parola, JWT veya kişisel veri konsola yazdırılmaz.

## 4. QR Bilet ve Dijital Üye Kimlik Kartı Güvenliği
- [x] **Tahmin Edilemez Token Zorunluluğu:** Etkinlik QR bileti ve dijital üye kartı yalnızca sunucunun ürettiği kriptografik `qr_token` değerini taşır; sıralı `user_id` veya `event_id` doğrudan QR içine konulamaz (`QrTokenSecurity`).
- [x] **Replay Koruması:** Etkinlik kapısında QR okutma (`POST /api/v1/admin/events/:id/check-in`) ortak backend'de atomik transaction ile `REGISTERED -> ATTENDED` geçişi yapar ve mükerrer okutmayı engeller.

## 5. Blog / Makale / Haber İçerik ve FCM Push Güvenliği
- [ ] **Markdown XSS / Link Güvenliği (`#10`):** Blog ve teknik makale render katmanında yalnızca `flutter_markdown` kullanılmalı; ham HTML/JavaScript çalıştırılmamalı ve harici linklerde yalnızca `http`/`https` şemalarına izin verilmelidir.
- [ ] **Push Bildirim & Deep-Link Güvenliği (`#11`):** FCM bildirim yükünde (payload) parola/token/PII taşınmamalı; bildirime tıklandığında GoRouter yönlendirmesi yalnızca tanımlı uygulama içi rota beyaz listesine izin vermelidir.

---

## 6. Sprint 1 PR Güvenlik Denetim Kaydı

| PR | Görev | Sorumlu | Güvenlik & QA Sonucu |
| --- | --- | --- | --- |
| `#16` | `#1` Flutter Çekirdek & Dio | `@omERdem555` | Onaylandı & Merge edildi |
| `#17` | `#4` Tasarım Sistemi & Tokenlar | `@yilizesmanur2321-cmd` | Çakışma çözüldü, Onaylandı & Merge edildi |
| `#18` | `#2` Flutter CI & EnvConfig | `@bulutsrttt` | Onaylandı & Merge edildi |
| `#19` | `#6` DTO, Mock & Secure Storage | `@omERdem555` | Sözleşme eşlendi, Onaylandı & Merge edildi |
| `#20` | `#7` Splash, Giriş & Kayıt | `@AHMETCANDGMZ` | Onaylandı & Merge edildi |
| `#21` | `#8` Profil & Dijital QR Kart | `@AHMETCANDGMZ` | `app_router.dart` birleştirildi, Onaylandı & Merge edildi |
| `#22` | `#15` FCM Ortam, Flavors & APK CI | `@bulutsrttt` | Onaylandı & Merge edildi |
