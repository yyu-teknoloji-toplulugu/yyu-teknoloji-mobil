# YYÜ Teknoloji Mobil — Sprint 2 Planı (20 – 27 Aralık 2026)

Sprint 1'deki tüm temel ekranlar ve altyapı (`#1`–`#15`) tamamlanıp `main`'e alındıktan sonra **Sprint 2** hedefi; uygulamanın **gerçek NestJS Backend + Firebase/FCM ile uçtan uca bağlanması**, eksik topluluk modüllerinin (Komiteler, Başvuru, Şifremi Unuttum, Profil Düzenleme, Kayıt İptali, Karanlık Tema, Çevrimdışı Önbellek) eklenmesi ve yetkili ekipler için **Mobil Kamera QR Check-in Okuyucu**nun geliştirilmesidir.

---

## 1. Sprint 2 Görev Dağılımı (17 Görev — Tam Ekip)

| Üye | GitHub | Atanan Sprint 2 Görevleri |
| --- | --- | --- |
| **Serhat Pulat** | `@srhatplt0` | **#27** Üye QR Token (`member_qr_token`), Başvuru İlişkisi, Kayıt İptali & Bildirim Tercihi DB Şeması |
| **Medine Akıncı** | `@medineakinci1212-tech` | **#28** Profil Güncelleme, Parola Değiştirme, Üye QR Token & Başvurularım API · **#29** Kayıt İptali, Detay Deep-Link & Bildirim Tercihi API |
| **Esmanur Yıldız** | `@yilizesmanur2321-cmd` | **#30** Komiteler, Başvuru, Profil Düzenleme, Şifremi Unuttum & Dark Mode Figma · **#31** Yönetici Mobil QR Okuyucu & Çevrimdışı Durum Tasarımları |
| **Ömer Erdem** | `@omERdem555` | **#32** Canlı NestJS API Entegrasyonu (`ENABLE_MOCK_API=false`) · **#33** Sprint 2 DTO'ları, Tema Yönetimi & Çevrimdışı Önbellek · **#34** Deep-Link Detay Yönlendirme & Pagination |
| **Ahmet Can Doğmaz** | `@AHMETCANDGMZ` | **#35** Şifremi Unuttum, Parola Sıfırlama & Aktivasyon · **#36** Profil Düzenleme, Parola Değiştirme & Ayarlar · **#37** Komiteler & Topluluk/Komite Başvuru Ekranları |
| **Deniz Bilici** | `@bilicid533-hash` | **#38** Etkinlik Kayıt İptali, Pagination, Takvim & Paylaşım · **#39** Yetkili Mobil QR Check-in Kamera Okuyucu · **#40** Blog Arama, Etiket, Yer İmleri & FCM Deep-Link Testi |
| **Bulut Sarıtaş** | `@bulutsrttt` | **#41** Staging Backend + Gerçek Firebase/FCM & CI Secrets · **#42** iOS CI Derleme, Android Signed `.aab` & Crash İzleme |
| **Barış Someroğlu** | `@barissomeroglu10` | **#43** Canlı API IDOR/RBAC Testleri, Kamera QR İzni & Sprint 2 PR Güvenlik Kapısı |

---

## 2. Sıralı Bağımlılık Haritası

```mermaid
flowchart LR
    I27["#27 Serhat: Sprint 2 DB Şeması"] --> I28["#28 Medine: Profil/QR/Başvuru API"]
    I27 --> I29["#29 Medine: Kayıt İptal/Deep-Link/Prefs API"]
    I28 --> I32["#32 Ömer: Canlı NestJS API Entegrasyonu"]
    I29 --> I32
    I32 --> I33["#33 Ömer: Sprint 2 DTO, ThemeMode & Cache"]
    I29 --> I34["#34 Ömer: Deep-Link Detay & Pagination"]
    I32 --> I34

    I30["#30 Esmanur: Komite/Profil/Kurtarma/Dark Figma"] --> I35["#35 Ahmet Can: Şifremi Unuttum & Aktivasyon"]
    I32 --> I35
    I30 --> I36["#36 Ahmet Can: Profil Düzenleme & Ayarlar"]
    I28 --> I36
    I33 --> I36
    I30 --> I37["#37 Ahmet Can: Komiteler & Başvuru Formu"]
    I28 --> I37
    I33 --> I37

    I29 --> I38["#38 Deniz: Kayıt İptali, Pagination & Takvim"]
    I34 --> I38
    I31["#31 Esmanur: Mobil QR Okuyucu Figma"] --> I39["#39 Deniz: Yetkili Kamera QR Check-in"]
    I32 --> I39
    I33 --> I40["#40 Deniz: Blog Arama, Yer İmleri & FCM Test"]
    I34 --> I40

    I41["#41 Bulut: Staging Backend & Gerçek FCM"] --> I42["#42 Bulut: iOS CI, Signed AAB & Sentry"]
    I43["#43 Barış: Security & QA Kapısı"] -.-> I32
    I43 -.-> I36
    I43 -.-> I39
    I43 -.-> I40
```

---

## 3. Geliştiriciler İçin Sprint 2 Başlangıç Hatırlatmaları
1. **Güncel `main`'den Branch Açın:** `git checkout main && git pull origin main && git checkout -b feat/<gorev-adi>`
2. **Android Flavor Zorunluluğu:** Emülatör/cihaz çalıştırırken mutlaka `flutter run --flavor dev` kullanın.
3. **PR Kuralları:** PR açıklamasına `Closes #<issue_no>` ekleyin ve `.antigravityrules` ile `docs/mobile-security-checklist.md` standartlarını koruyun.
