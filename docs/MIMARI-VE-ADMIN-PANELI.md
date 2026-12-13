# YYÜ Teknoloji Topluluğu — Mobil Mimari ve Tek Merkezi Admin Paneli Kararı

Bu belge, `yyu-teknoloji-mobil` (Flutter) ile `yyu-teknoloji-web` (Next.js + NestJS + PostgreSQL) arasındaki ortak sistem mimarisini, **Tek Merkezi Admin Paneli** kararını ve Sprint 1 görev bağımlılıklarını açıklar.

## 1. Mimari Karar: Neden Tek Merkezi Admin Paneli?

Web sitesi ve mobil uygulama aynı topluluğa, aynı üyelere ve aynı içeriklere hizmet etmektedir. Bu nedenle **ayrı iki admin paneli veya ayrı iki backend yerine Tek Merkezi Backend + Tek Merkezi Admin Paneli** mimarisi seçilmiştir:

| Bileşen | Konum | Sorumluluk |
| --- | --- | --- |
| **Tek Merkezi Admin Paneli** (`/admin`) | `yyu-teknoloji-web` (`apps/web`) | Blog yazıları, teknik makaleler, haberler, etkinlik oluşturma, başvuru yönetimi, **kapıda QR yoklama (check-in)** ve **mobil push bildirim kampanyası gönderme** |
| **Ortak Backend API** (`/api/v1`) | `yyu-teknoloji-web` (`apps/api` — NestJS + Prisma) | JWT Auth & RBAC, Etkinlik/Kayıt/QR Token üretimi, Blog/Haber CMS uçları, FCM Push Notification servisi |
| **Ortak Veritabanı** | PostgreSQL (`Serhat Pulat @srhatplt0`) | `users`, `roles`, `events`, `event_registrations`, `blog_posts`, `announcements`, `device_tokens`, `notifications`, `audit_logs` |
| **Mobil Uygulama** | `yyu-teknoloji-mobil` (Flutter) | Öğrenci/üye deneyimi: Giriş/Kayıt, Ana Akış, Etkinlik Kayıt & **Kayıt QR Bilet Gösterme**, **Blog/Makale/Haber Okuma**, **Bildirim Merkezi (FCM)**, **Dijital QR Üye Kartı** |

### Bu Mimari Neden En Sağlam Seçenektir?
1. **Tek Veri Kaynağı (Single Source of Truth):** Yönetim kurulu veya editör `/admin` üzerinden bir etkinlik, haber veya blog makalesi yayınladığında hem Web Sitesinde hem Flutter Mobil Uygulamada anında görünür.
2. **Ortak QR Bilet Ekosistemi:** Üye webden de mobilden de etkinliğe kayıt olsa `event_registrations` tablosunda tek bir kriptografik `qr_token` üretilir; mobil uygulamada "QR Biletim" ekranında açılır ve etkinlik kapısında görevli `/admin/checkin` ekranından okutur.
3. **Tek Noktadan Push Bildirim Tetikleme:** Yeni bir etkinlik veya duyuru yayınlandığında `/admin` panelinden "Bildirim Gönder" seçeneğiyle `POST /api/v1/admin/notifications/broadcast` tetiklenir ve tüm kayıtlı mobil cihazlara FCM üzerinden anlık bildirim gider.
4. **Tek RBAC & Güvenlik Yüzeyi:** Yetki kontrolü (`SUPER_ADMIN`, `BOARD_MEMBER`, `EDITOR`, `COMMITTEE_LEAD`, `MEMBER`) tek bir NestJS API kapısında denetlenir.

---

## 2. Flutter Mobil Klasör Mimarisi (Feature-First)

```text
lib/
├── main.dart
├── app.dart
├── core/
│   ├── config/          # .env okuma ve uygulama sabitleri
│   ├── errors/          # Standart hata sınıfları (kullanıcı dostu mesaj eşleme)
│   ├── network/         # Merkezi DioClient, AuthInterceptor, MockInterceptor
│   ├── router/          # GoRouter rotaları ve Bottom Navigation ShellRoute
│   ├── storage/         # SecureStorageService (flutter_secure_storage)
│   └── theme/           # Figma token'larına dayalı AppTheme (renkler, tipografi)
├── shared/
│   ├── models/          # Ortak DTO modelleri (User, Event, BlogPost, Notification)
│   └── widgets/         # Ortak butonlar, boş/hata/loading kartları, QR kart çerçevesi
└── features/
    ├── auth/            # Splash, Login, Register (Ahmet Can)
    ├── profile/         # Üye Profili, Katılım Geçmişi, Dijital QR Kimlik Kartı (Ahmet Can)
    ├── home/            # Ana Akış: Yaklaşan etkinlikler, haberler & öne çıkanlar (Deniz)
    ├── events/          # Etkinlik Detay, Tek Tıkla Kayıt, Kayıt QR Bilet Ekranı (Deniz)
    ├── blog/            # Blog, Teknik Makale ve Haberler liste + okuma ekranı (Deniz)
    └── notifications/   # FCM Token yönetimi & Bildirim Merkezi ekranı (Deniz)
```

---

## 3. Uçtan Uca Kritik Akışlar

### A. Etkinlik Kayıt & Mobil QR Bilet -> Admin Check-in Akışı
```mermaid
sequenceDiagram
    participant U as Öğrenci (Flutter Mobil)
    participant API as Ortak NestJS API
    participant DB as PostgreSQL
    participant A as Görevli (/admin/checkin)

    U->>API: POST /api/v1/events/:id/register (Bearer JWT)
    API->>DB: event_registrations kaydı + kriptografik qr_token oluştur
    API-->>U: 201 Created (qr_token, status: REGISTERED)
    U->>U: Kayıt QR Bilet Ekranında qr_flutter ile QR çiz
    A->>API: POST /api/v1/admin/events/:id/check-in (qr_token)
    API->>DB: Token doğrula -> status: ATTENDED, audit_logs yaz
    API-->>A: 200 OK (Giriş Onaylandı - Katılımcı Bilgisi)
```

### B. Tek Admin Panelinden Mobil Push Bildirim Akışı
```mermaid
sequenceDiagram
    participant A as Yönetici (/admin)
    participant API as Ortak NestJS API
    participant FCM as Firebase Cloud Messaging
    participant M as Üye (Flutter Mobil)

    M->>API: POST /api/v1/me/device-tokens (FCM token + platform)
    A->>API: POST /api/v1/admin/notifications/broadcast (Etkinlik/Haber)
    API->>FCM: Aktif device_tokens listesine push gönder + notifications kaydet
    FCM-->>M: Anlık Bildirim (Tıklayınca GoRouter ile ilgili etkinliğe/makaleye gider)
```

---

## 4. Sprint 1 Görev ve Bağımlılık Haritası (`yyu-teknoloji-mobil`)

```mermaid
flowchart LR
    I2["#2 DevOps: .env.example & CI"] --> I1["#1 Ömer: Flutter Çekirdek & Dio"]
    I4["#4 Esmanur: Tasarım Sistemi & Core Figma"] --> I1
    I4 --> I5["#5 Esmanur: Blog, QR, Bildirim & Profil Figma"]
    I4 --> I7["#7 Ahmet Can: Splash & Login/Register"]
    I1 --> I6["#6 Ömer: DTO Modelleri, Mock & Secure Storage"]
    I6 --> I7
    I7 --> I8["#8 Ahmet Can: Profil & Dijital QR Kart"]
    I5 --> I8
    I5 --> I9["#9 Deniz: Ana Akış, Etkinlik & Kayıt QR Bilet"]
    I6 --> I9
    I5 --> I10["#10 Deniz: Blog, Makale & Haberler"]
    I6 --> I10
    I12["#12 Serhat Pulat: Push & Haber DB Şeması"] --> I13["#13 Medine: FCM & Admin Push API"]
    I2 --> I14["#14 Bulut: FCM Ortamı & Test APK CI"]
    I13 --> I11["#11 Deniz: FCM Push & Bildirim Merkezi"]
    I14 --> I11
    I5 --> I11
    I6 --> I11
    I3["#3 Barış: Security & QA PR Kapısı"] -.-> I1
    I3 -.-> I6
    I3 -.-> I7
    I3 -.-> I9
    I3 -.-> I11
```
