# Firebase/FCM Ortam Yapılandırması, Çoklu Ortam ve Android Test APK Dağıtım Rehberi

Bu belge, `yyu-teknoloji-mobil` (Flutter) projesinde **#15** kapsamında kurulan çoklu ortam (`dev` / `staging` / `prod`), Android `productFlavors`, güvenli Firebase/FCM yapılandırması ve Android Test APK dağıtım (CI/CD) akışını açıklar.

> **Zorunlu Güvenlik Kuralı (`.antigravityrules`):** `google-services.json`, `GoogleService-Info.plist`, `firebase_options.dart`, `.env` (`.env.example` hariç), `key.properties`, `*.jks`, `*.keystore` ve service account JSON dosyaları **ASLA** Git deposuna commit edilmez.

---

## 1. Ortamlar ve Android `productFlavors` Matrisi

Aynı Android test cihazında üç ortamın yan yana kurulabilmesi için `android/app/build.gradle.kts` içinde üç `productFlavor` tanımlanmıştır:

| Ortam (`APP_ENV`) | Android Flavor | Android `applicationId` | Uygulama Başlığı | Mock API |
| --- | --- | --- | --- | --- |
| `development` (`dev`) | `dev` | `tr.edu.yyu.yyu_teknoloji_mobil.dev` | `YYÜ Teknoloji (Dev)` | Opsiyonel (varsayılan `true`) |
| `staging` | `staging` | `tr.edu.yyu.yyu_teknoloji_mobil.staging` | `YYÜ Teknoloji (Staging)` | Opsiyonel (varsayılan `false`) |
| `production` (`prod`) | `prod` | `tr.edu.yyu.yyu_teknoloji_mobil` | `YYÜ Teknoloji` | **Daima `false`** (`HTTPS` zorunlu) |

### Yerel Çalıştırma ve Derleme Komutları

Önce `.env.example` dosyasını kopyalayın (`flutter_dotenv` asset paketlemesi için kök dizinde `.env` bulunmalıdır):

```bash
cp .env.example .env
# Windows PowerShell:
# copy .env.example .env
```

Ardından hedef ortama göre `--flavor` ve `--dart-define` parametreleriyle çalıştırın (`--dart-define` değerleri `.env` değerlerini ezer):

```bash
# Development (Mock API açık, FCM kapalı — sıfır Firebase kurulumu ile çalışır)
flutter run --flavor dev --dart-define=APP_ENV=dev --dart-define=ENABLE_MOCK_API=true --dart-define=ENABLE_FCM=false

# Staging (Gerçek staging API + FCM aktif)
flutter run --flavor staging \
  --dart-define=APP_ENV=staging \
  --dart-define=API_BASE_URL=https://staging-api.ornek-alan-adi.edu.tr/api/v1 \
  --dart-define=ENABLE_MOCK_API=false \
  --dart-define=ENABLE_FCM=true

# Android Dev Debug APK (yerel derleme)
flutter build apk --debug --flavor dev --dart-define=APP_ENV=dev
```

> **Not:** `productFlavors` aktif olduğu için tüm Android `flutter run` ve `flutter build apk` komutlarında `--flavor dev|staging|prod` parametresi verilmelidir.

---

## 2. Firebase / FCM Kurulumu (Sıfır Hardcoded Sır)

### A. Firebase Console Uygulama Kayıtları
Firebase Console'da (tercihen `dev`/`staging` ve `prod` ayrı projelerde veya aynı projede ayrı uygulamalar halinde) aşağıdaki Android paket kimliklerini kaydedin:
- `tr.edu.yyu.yyu_teknoloji_mobil.dev` -> dosyayı yerel makinede `android/app/src/dev/google-services.json` konumuna koyun.
- `tr.edu.yyu.yyu_teknoloji_mobil.staging` -> `android/app/src/staging/google-services.json`
- `tr.edu.yyu.yyu_teknoloji_mobil` -> `android/app/src/prod/google-services.json`
- iOS için indirilen `GoogleService-Info.plist` dosyasını yalnızca yerel `ios/Runner/GoogleService-Info.plist` konumuna koyun (commit etmeyin).

### B. Koşullu Google Services ve Güvenli Başlatma
- `android/app/build.gradle.kts`, `google-services.json` dosyası mevcut değilse `com.google.gms.google-services` eklentisini uygulamaz; böylece Firebase dosyası olmayan ekip üyeleri ve PR CI derlemeleri kırılmaz.
- `lib/core/config/firebase_initializer.dart`:
  - `ENABLE_FCM=false` iken Firebase'i başlatmaz (`FirebaseBootstrapStatus.disabled`).
  - `ENABLE_FCM=true` iken önce `FirebaseEnvConfig` (`--dart-define` / `.env`) anahtarlarını, yoksa native `google-services.json` / `GoogleService-Info.plist` yapılandırmasını kullanır.
  - Yapılandırma eksikse uygulama çökmez (`FirebaseBootstrapStatus.skippedNotConfigured`), gizli anahtar/token konsola yazdırılmaz.

### C. `#11` (Bildirim Merkezi) ve `#14` (Backend FCM) Entegrasyon Sözleşmesi
- **Mobil (`#11` — Deniz):**
  - `ref.watch(isFcmReadyProvider)` ile FCM altyapısının hazır olup olmadığını kontrol edin.
  - `ref.watch(firebaseBootstrapResultProvider)` ile detaylı başlatma durumunu okuyun.
  - `ref.watch(envConfigProvider).fcmDefaultChannelId` (varsayılan `yyu_teknoloji_notifications`) değerini yerel bildirim kanalı ile eşleyin.
  - Çıkış (`logout`) akışında cihaz FCM token'ını sunucudan pasifleştirin (`.antigravityrules` §2).
- **Backend (`#14` — Medine):**
  - Android push payload içinde `android.notification.channel_id` alanını `yyu_teknoloji_notifications` ile eşleyin (`AndroidManifest.xml` meta-data ile uyumlu).

---

## 3. Android Test APK Dağıtım Akışı (GitHub Actions CD)

İş akışı: [`.github/workflows/android-test-apk.yml`](../.github/workflows/android-test-apk.yml)

### Tetikleme Yolları
1. **Manuel (`Actions -> Android Test APK Distribution -> Run workflow`):**
   - `environment`: `dev` | `staging` | `prod`
   - `build_type`: `debug` | `profile` | `release`
   - `enable_mock_api`: `true` / `false` (`prod`'da otomatik `false`)
   - `enable_fcm`: `true` / `false`
   - `publish_prerelease`: GitHub Pre-Release oluşturma anahtarı
   - `release_notes`: Opsiyonel QA sürüm notları
2. **Git Tag ile Otomatik Pre-Release:**
   - `v*-test*`, `v*-rc*` veya `staging-*` etiketi push edildiğinde otomatik olarak `staging` flavor ile `release` APK derlenir ve **GitHub Pre-Release** yayınlanır.

### GitHub Environments & Secrets Tablosu

GitHub Repo `Settings -> Environments` altında **`dev`**, **`staging`** ve **`prod`** ortamlarını oluşturup ilgili anahtarları tanımlayın:

| Ad | Tür | Zorunluluk | Açıklama |
| --- | --- | --- | --- |
| `API_BASE_URL` | Secret veya Variable | `prod`'da zorunlu | Ortama özel NestJS API adresi (`https://.../api/v1`) |
| `API_TIMEOUT_MS` | Variable | Opsiyonel (`15000`) | HTTP zaman aşımı (ms) |
| `FCM_DEFAULT_CHANNEL_ID` | Variable | Opsiyonel | Varsayılan Android bildirim kanalı kimliği |
| `FCM_DEFAULT_CHANNEL_NAME` | Variable | Opsiyonel | Varsayılan Android bildirim kanalı adı |
| `ANDROID_GOOGLE_SERVICES_JSON_B64` | Secret | FCM aktifse zorunlu | İlgili flavor'a ait `google-services.json` dosyasının tek satır Base64 kodlaması |
| `ANDROID_KEYSTORE_B64` | Secret | `prod` release için zorunlu | `.jks` / `.keystore` dosyasının tek satır Base64 kodlaması |
| `ANDROID_KEYSTORE_PASSWORD` | Secret | `prod` release için zorunlu | Keystore parolası |
| `ANDROID_KEY_ALIAS` | Secret | `prod` release için zorunlu | Key alias adı |
| `ANDROID_KEY_PASSWORD` | Secret | `prod` release için zorunlu | Key parolası |
| `FIREBASE_APP_ID` | Secret | Opsiyonel (App Distribution) | Firebase Android App ID (`1:...:android:...`) |
| `FIREBASE_SERVICE_ACCOUNT_JSON` | Secret | Opsiyonel (App Distribution) | Firebase App Distribution yetkili Service Account JSON içeriği |
| `FIREBASE_TESTER_GROUPS` | Variable | Opsiyonel (`qa-testers`) | Firebase App Distribution test grubu adı |

#### Yerel Release Keystore Oluşturma ve İmzalı `prod` APK Derleme
`REQUIRE_RELEASE_SIGNING=true` aktifken imzasız üretim APK'sı üretilmesine güvenlik gereği izin verilmez. Yerelde imzalı release APK test etmek için:

```powershell
# 1. Yerel keystore oluşturun (android/release-keystore.jks gitignored'dır, ASLA commit edilmez)
keytool -genkey -v -keystore android\release-keystore.jks -storetype JKS -keyalg RSA -keysize 2048 -validity 10000 -alias yyu-teknoloji-release

# 2. Şablondan yerel android/key.properties oluşturup parolalarınızı girin (gitignored)
Copy-Item android\key.properties.example android\key.properties

# 3. İmzalı prod release APK derleyin
$env:REQUIRE_RELEASE_SIGNING = "true"
flutter build apk --release --flavor prod --dart-define=APP_ENV=prod --dart-define=API_BASE_URL=https://api.example.edu.tr/api/v1 --dart-define=ENABLE_MOCK_API=false
Remove-Item Env:REQUIRE_RELEASE_SIGNING
```

> Dahili test APK'sı için release keystore olmadan derleme yapacaksanız `REQUIRE_RELEASE_SIGNING` değişkenini temizleyip (`Remove-Item Env:REQUIRE_RELEASE_SIGNING`) `dev` veya `staging` flavor ile derleyin.

#### Base64 Dönüştürme Örnekleri
```powershell
# PowerShell (Windows) — google-services.json için:
[Convert]::ToBase64String([IO.File]::ReadAllBytes("android\app\src\staging\google-services.json"))
```
```bash
# macOS / Linux:
base64 -w 0 android/app/src/staging/google-services.json
```

### Dağıtım Çıktıları ve QA Doğrulama
Her başarılı CD koşusunda:
1. **Quality Gate:** Gizli dosya taraması + `flutter analyze` + `flutter test` geçmeden APK üretilmez.
2. **GitHub Actions Artifact:** `yyu-teknoloji-mobil-<flavor>-<build_type>-v<version>+<run_number>.apk` ve `SHA256SUMS.txt` 14 gün saklanır.
3. **GitHub Pre-Release:** `publish_prerelease=true` veya test/rc tag'i ile sürüm sayfasında indirilebilir APK + SHA-256 doğrulama özeti yayınlanır.
4. **Firebase App Distribution (Koşullu):** `FIREBASE_APP_ID` ve `FIREBASE_SERVICE_ACCOUNT_JSON` tanımlıysa APK otomatik olarak test grubuna iletilir.
5. **Temizlik:** `if: always()` adımıyla runner üzerindeki tüm geçici `.env`, `google-services.json`, keystore ve service account dosyaları silinir.
