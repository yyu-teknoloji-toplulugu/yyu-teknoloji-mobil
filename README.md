# YYÜ Teknoloji Topluluğu Mobil Uygulaması (`yyu-teknoloji-mobil`)

Van Yüzüncü Yıl Üniversitesi (YYÜ) Teknoloji Topluluğu üyelerinin ve kampüsteki öğrencilerin topluluk ekosistemine tek noktadan erişebileceği resmi **Flutter (iOS & Android)** mobil uygulamasıdır.

> **Yeni başlayan ekip üyeleri için adım adım kurulum, Google Antigravity IDE, AI Pro hesap bağlantısı ve Git/PR kullanım rehberi:** [`EKIP-BASLANGIC-REHBERI.txt`](EKIP-BASLANGIC-REHBERI.txt)

## 1. Proje Amacı, Teknoloji Yığını ve Modüller

- **Mobil Teknoloji Yığını:** **Flutter (Dart)**, Riverpod (`flutter_riverpod`), GoRouter (`go_router`), Dio (`dio`), `flutter_secure_storage`, `flutter_dotenv`, `qr_flutter`, `flutter_markdown`, `firebase_messaging` (FCM).
- **Ortak Backend & Tek Merkezi Admin Paneli:** Mobil uygulama, `yyu-teknoloji-web` reposundaki ortak **NestJS + Prisma + PostgreSQL** REST API'sine bağlanır ve Web Sitesi ile **tek bir merkezi Admin Paneli (`/admin`)** üzerinden beslenir. Detaylı mimari kararları için [`docs/MIMARI-VE-ADMIN-PANELI.md`](docs/MIMARI-VE-ADMIN-PANELI.md) dosyasına bakın.

### Temel Uygulama Modülleri
- **Kimlik Doğrulama ve Üye Profili:** Öğrenci kayıt/giriş işlemleri, güvenli JWT oturum yönetimi (Secure Storage), katılım geçmişi, komite bilgileri ve dijital **QR Üye Kimlik Kartı**.
- **Ana Akış (Etkinlik & Duyuru / Haberler):** Hackathon, ideathon, eğitim ve buluşmaların dinamik listesi, duyurular ve topluluk haberleri.
- **Tek Tıkla Etkinlik Kaydı & QR Bilet Gösterme:** Uygulama içinden etkinliklere tek tıkla kayıt olma, başvuru durumunu takip etme ve etkinlik kapısında okutulacak kriptografik **Kayıt QR Biletini** gösterme.
- **Blog & Teknik Makaleler:** Topluluk üyelerinin yayınladığı teknik makaleler, blog yazıları ve haberler (kategori/etiket filtreleme, arama, okuma ekranı).
- **Anlık Bildirimler (Push Notifications):** Yeni etkinlikler, haberler, başvuru sonuçları ve etkinlik hatırlatmaları için FCM push bildirimleri + uygulama içi Bildirim Merkezi.

## 2. Proje Ekibi ve Görev Dağılımı

| Rol | İsim | GitHub | Sorumluluk Alanı |
| --- | --- | --- | --- |
| Proje Lideri & Siber Güvenlik / QA Tek Yetkilisi | Barış Someroğlu | `@barissomeroglu10` | Genel koordinasyon, mimari onaylar, GitHub yönetimi, PR/Güvenlik/QA onayları |
| UI / UX Tasarımcısı | Esmanur Yıldız | `@yilizesmanur2321-cmd` | Tasarım sistemi, alt navigasyon, tüm ekran akışları ve Figma prototipleri |
| Mobil Geliştirici (Mimari & Entegrasyon) | Ömer Erdem | `@omERdem555` | Flutter proje iskeleti, GoRouter, Riverpod, Dio API Client, DTO & Secure Storage |
| Mobil Geliştirici (Kimlik & Profil) | Ahmet Can Doğmaz | `@AHMETCANDGMZ` | Splash, giriş/kayıt ekranları, form doğrulama, üye profili ve dijital QR kart |
| Mobil Geliştirici (Etkinlik, Blog & Bildirim) | Deniz Bilici | `@bilicid533-hash` | Ana akış, etkinlik kayıt/QR bilet ekranı, blog/makale/haberler, FCM bildirim merkezi |
| Ortak Backend & API Geliştiricisi | Medine Akıncı | `@medineakinci1212-tech` | Ortak NestJS REST API, JWT/RBAC, QR bilet/check-in ve FCM bildirim uç noktaları |
| Veritabanı Mimarı | Serhat Pulat | `@srhatplt0` | Ortak PostgreSQL + Prisma şeması (`device_tokens`, `notifications`, QR/Blog tabloları) |
| DevOps, Sunucu & Deployment | Bulut Sarıtaş | `@bulutsrttt` | Flutter CI/CD (GitHub Actions), `.env.example`, FCM ortamı ve test APK dağıtımı |

## 3. Çalışma Akışı ve Git Kuralları

- **Merkezi Pano:** Tüm görevler **YYÜ Teknoloji Topluluğu Yazılım Komitesi - Master Board** üzerinden takip edilir (`Backlog -> Todo -> Üzerinde çalışılanlar -> In Review (PR) -> Done`).
- **Contract-First Geliştirme:** Mobil geliştiriciler Backend uç noktaları tamamlanmadan önce `.env` içindeki `ENABLE_MOCK_API=true` bayrağı ve örnek JSON verileriyle paralel geliştirme yapar.
- **Branch Stratejisi:** `main` branch'ine doğrudan push yapmak yasaktır. Her görev için `feat/<modul-adi>` veya `fix/<hata-adi>` branch'i açılır.
- **Pull Request & Onay:** Her PR açıklamasında ilgili görev `Closes #<issue_no>` ile bağlanır ve `.github/CODEOWNERS` gereği `@barissomeroglu10` onayından geçer.

## 4. Hızlı Başlangıç ve Ortam Yapılandırması

```bash
# 1. Ortam dosyasını şablondan kopyalayın (.env kesinlikle commit edilmez)
cp .env.example .env
# Windows PowerShell için:
# copy .env.example .env

# 2. Bağımlılıkları yükleyin, analiz ve testleri çalıştırın
flutter pub get
flutter analyze
flutter test
```

### Ortam Değişkenleri (`.env`, `--dart-define`) ve Android Flavors
- Ortam yapılandırması `lib/core/config/env_config.dart` ve `lib/core/config/firebase_env_config.dart` üzerinden `flutter_dotenv` (`.env`) ve derleme anı `--dart-define` parametreleriyle yönetilir (`--dart-define` değerleri `.env` değerlerini ezer).
- Kaynak kod içine hiçbir API adresi, anahtar veya Firebase yapılandırması sabitlenmez; yalnızca `.env.example` commit edilir.
- Android tarafında üç `productFlavor` tanımlıdır: `dev` (`.dev`), `staging` (`.staging`) ve `prod` (`tr.edu.yyu.yyu_teknoloji_mobil`). Farklı bir ortamla çalıştırmak için:

```bash
# Development (mock API, FCM kapalı)
flutter run --flavor dev --dart-define=APP_ENV=dev --dart-define=ENABLE_MOCK_API=true --dart-define=ENABLE_FCM=false

# Staging (gerçek API + FCM)
flutter run --flavor staging --dart-define=APP_ENV=staging --dart-define=API_BASE_URL=https://staging-api.ornek-alan-adi.edu.tr/api/v1 --dart-define=ENABLE_MOCK_API=false --dart-define=ENABLE_FCM=true
```

### CI/CD Pipeline ve Test APK Dağıtımı (GitHub Actions)
- `.github/workflows/flutter-ci.yml` her `main` push'unda ve `main` hedefli Pull Request'te otomatik olarak çalışır:
  1. **Güvenlik ve Şablon Kontrolü:** `.env`, `google-services.json`, `GoogleService-Info.plist`, `firebase_options.dart`, `key.properties`, service account ve imzalama anahtarlarının Git'te takip edilmediğini; kaynak kodda gömülü gizli anahtar olmadığını ve `.env.example` içinde zorunlu anahtarların tanımlı olduğunu doğrular.
  2. **Analiz ve Test:** CI içinde `.env.example`'dan geçici `.env` üretir; `flutter pub get`, `flutter analyze` ve `flutter test --coverage` adımlarını çalıştırır.
  3. **Android Dev Debug Build:** `flutter build apk --debug --flavor dev` ile Android flavor derlemesini ve `.env` asset paketlemesini doğrular.
- `.github/workflows/android-test-apk.yml` manuel (`workflow_dispatch`) veya test/rc tag (`v*-test*`, `v*-rc*`, `staging-*`) ile çalışır; `dev`/`staging`/`prod` flavor'ları için SHA-256 doğrulamalı Test APK üretir, **GitHub Actions Artifact**, **GitHub Pre-Release** ve (secret'lar tanımlandığında) **Firebase App Distribution** üzerinden dağıtır.
- Detaylı Firebase/FCM kurulumu, GitHub Environments/Secrets tablosu ve QA dağıtım rehberi için [`docs/FIREBASE-FCM-VE-APK-DAGITIM.md`](docs/FIREBASE-FCM-VE-APK-DAGITIM.md) dosyasına bakın.

Detaylı güvenlik ve kodlama kuralları için [`.antigravityrules`](.antigravityrules) ile [`docs/mobile-security-checklist.md`](docs/mobile-security-checklist.md), Sprint 2 yol haritası için [`docs/SPRINT-2-PLANI.md`](docs/SPRINT-2-PLANI.md), başlangıç rehberi için [`EKIP-BASLANGIC-REHBERI.txt`](EKIP-BASLANGIC-REHBERI.txt) ve proje tanımı için [`yyu-teknoloji-mobil.txt`](yyu-teknoloji-mobil.txt) dosyalarını inceleyin.
