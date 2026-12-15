# YYÜ Teknoloji Topluluğu — Core Ekran Tasarımları (Issue #4)

Bu belge, **Issue #4** kapsamında tasarlanan 4 temel ekranın (**Splash, Onboarding, Login, Register**) görsel düzenini, metin/renk/boşluk ölçülerini, form doğrulama kurallarını ve uçtan uca yönlendirme akışını tanımlar.

> **Referans Ekran Ölçüsü:** `390 × 844 px` (Yatay kenar boşluğu `20px`, tüm ekranlarda `Inter` fontu ve yalnızca metin tabanlı **`YYÜ TEKNOLOJİ TOPLULUĞU`** wordmark'ı kullanılır.)

---

## 1. Uçtan Uca Kullanıcı Akışı

```mermaid
flowchart TD
    S["/splash\n(Oturum & Onboarding Kontrolu)"] -->|"Ilk acilis"| O["/onboarding\n(3 Slayt Tanitim)"]
    S -->|"Onboarding goruldu\nToken yok"| L["/login\n(Giris Yap)"]
    S -->|"Gecerli JWT\n(SecureStorage)"| H["/home\n(Bottom Navigation Shell)"]
    O -->|"Atla / Basla"| L
    L -->|"Hesabim yok -> Kayit Ol"| R["/register\n(Uye Ol)"]
    R -->|"Zaten hesabim var -> Giris Yap"| L
    L -->|"Basarili giris"| H
    R -->|"Basarili kayit"| H
```

---

## 2. Ekran 1: Splash Ekranı (`/splash`)

### Amaç ve Hissiyat
Kullanıcıyı kurumsal, modern ve güven veren lacivert ağırlıklı marka ekranıyla karşılamak; arka planda `SecureStorageService` üzerinden aktif oturum token'ı ve ilk açılış (`hasSeenOnboarding`) durumunu kontrol etmek.

### Görsel Düzen ve Ölçüler

```text
+---------------------------------------+
|  [Status Bar - Light Icons (#FFFFFF)] |
|                                       |
|        (yumusak elektrik mavisi       |
|         & turkuaz radial isilti)      |
|                                       |
|       VAN YUZUNCU YIL UNIVERSITESI    |  <- 11px, #22D3E6, +1.8px spacing
|            YYU TEKNOLOJI              |  <- 30px, ExtraBold 800, #FFFFFF
|              TOPLULUGU                |  <- 22px, Bold 700, #E8F0FF
|            ==============             |  <- 56x3px gradient (#1D5EFF -> #00B8C9)
|                                       |
|     Kampusun Teknoloji Ekosistemi     |  <- 14px, Regular, #C2CDDD
|                                       |
|                                       |
|                 ( o )                 |  <- 24px ince spinner (#22D3E6)
|       Oturum kontrol ediliyor...      |  <- 12px, #8B99AE
|                 v1.0.0                |  <- 11px, #4E5D75 (alt safe area + 16px)
+---------------------------------------+
```

### Tasarım Özellikleri
- **Arka Plan:** `gradient.brandHero` (`135°`, `#071426 → #0B1F3A → #132E54`), üst sağda `%16` opaklıkta `#1D5EFF` ve alt solda `%12` opaklıkta `#00B8C9` yumuşak radyal parıltı (uydurma logo veya karmaşık şekil içermez).
- **Marka İfadesi:** `BrandWordmark.heroDark` — tamamen tipografik **`YYÜ TEKNOLOJİ TOPLULUĞU`**.
- **Alt Yükleme Alanı:** Alt safe area'dan `36px` yukarıda `24px` çapında ince `CircularProgressIndicator` (`#22D3E6`, `strokeWidth: 2.5`) ve kısa durum metni.
- **Süre & Geçiş:** Minimum `1200ms` (titreme önlemek için), maksimum ağ/storage kontrolü kadar; yumuşak `300ms` fade geçişi.

---

## 3. Ekran 2: Onboarding Ekranı (`/onboarding`)

### Amaç ve Hissiyat
Uygulamayı ilk kez açan öğrenciye YYÜ Teknoloji Topluluğu mobil uygulamasının 3 ana değerini sade, hızlı ve modern 3 slaytta anlatmak.

### Slayt İçerikleri (3 Slayt)

| Slayt | Üst Kategori Rozeti | Başlık (`headlineLarge`, `#0B1F3A`) | Açıklama (`bodyLarge`, `#4E5D75`) | Görsel Kart Vurgusu |
| --- | --- | --- | --- | --- |
| **1 / 3** | `ETKİNLİK & QR BİLET` (`#E0F9FC` / `#008694`) | **Tek Tıkla Katıl, QR Biletinle Giriş Yap** | Hackathon, eğitim ve buluşmalara anında başvur; kriptografik QR biletini etkinlik kapısında hızlıca okut. | Lacivert + Turkuaz mini etkinlik & QR bilet illüstrasyon kartı |
| **2 / 3** | `BLOG & TEKNİK MAKALELER` (`#E8F0FF` / `#1D5EFF`) | **Kampüsten Teknoloji ve Yazılım İçerikleri** | Topluluk yazarlarının hazırladığı güncel teknik makaleleri, rehberleri ve duyuruları kategorilere göre keşfet. | Beyaz + Elektrik Mavisi makale okuma kartı önizlemesi |
| **3 / 3** | `ANLIK BİLDİRİMLER & PROFİL` (`#E6EDF7` / `#0B1F3A`) | **Hiçbir Fırsatı Kaçırma** | Yeni etkinlikler, başvuru sonuçları ve duyurular anında cebine gelsin; dijital üye kartın her zaman yanında olsun. | Bildirim kartı & dijital üye profil özeti görseli |

### Görsel Düzen ve Ölçüler

```text
+---------------------------------------+
| [YYU TEKNOLOJI TOPLULUGU]      [Atla] |  <- Ust bar: 56px, paddingX 20px
|                                       |
|  +---------------------------------+  |
|  |                                 |  |
|  |   [Modern UI Onizleme Karti]    |  |  <- Yukseklik: %42 ekran (~320px)
|  |   (radius 24px, #FFFFFF /       |  |     #FFFFFF zemin + 1px #DCE3EE
|  |    #F2F6FC yumusak teknoloji    |  |     + elektrik mavisi/turkuaz vurgu
|  |    kart kompozisyonu)           |  |
|  +---------------------------------+  |
|                                       |
|         [ ETKINLIK & QR BILET ]       |  <- Rozet pill (marginTop 24px)
|    Tek Tikla Katil, QR Biletinle      |  <- headlineLarge (26px Bold)
|              Giris Yap                |     marginTop 12px
|   Hackathon, egitim ve bulusmalara    |  <- bodyLarge (16px, #4E5D75)
|   aninda basvur; QR biletini okut.    |     marginTop 10px, max 3 satir
|                                       |
|              ====  o  o               |  <- Sayfa gostergesi (aktif 24x8px #1D5EFF,
|                                       |     pasif 8x8px #C2CDDD, gap 6px)
|  +---------------------------------+  |
|  |           Devam Et ->           |  |  <- Primary Button (52px, #1D5EFF)
|  +---------------------------------+  |     3. slaytta: "Basla"
+---------------------------------------+
```

### Tasarım Özellikleri
- **Arka Plan:** `#F6F8FB` (Açık gri).
- **Üst Bar:** Solda `BrandWordmark.authLight`, sağda Ghost buton `"Atla"` (`#4E5D75`, `14px` SemiBold — 3. slaytta gizlenir).
- **Sayfa Göstergesi (Indicator):** Aktif nokta `24 × 8 px` pill (`#1D5EFF`), pasif noktalar `8 × 8 px` daire (`#C2CDDD`), `200ms` akıcı genişlik animasyonu.
- **CTA Butonu:** 1. ve 2. slaytta `"Devam Et"`, 3. slaytta `"Başla"` (tıklandığında `hasSeenOnboarding = true` kaydedilip `/login`'e gider).

---

## 4. Ekran 3: Login (Giriş Yap) Ekranı (`/login`)

### Amaç ve Hissiyat
Kayıtlı üyelerin minimum sürtünmeyle, güvenli ve net doğrulama geri bildirimleriyle giriş yapmasını sağlamak.

### Görsel Düzen ve Ölçüler

```text
+---------------------------------------+
|  [|] YYU TEKNOLOJI TOPLULUGU          |  <- marginTop 24px, BrandWordmark.authLight
|                                       |
|  Tekrar Hos Geldin                    |  <- headlineLarge (26px Bold, #0B1F3A)
|  Topluluk hesabina giris yap ve       |  <- bodyMedium (14px, #4E5D75)
|  etkinlikleri takip etmeye devam et.  |
|                                       |
|  [!] E-posta veya parola hatali...    |  <- Kosullu Hata Banneri (sadece API hatasinda)
|                                       |
|  +---------------------------------+  |  <- Form Karti (#FFFFFF, radius 16px,
|  | E-posta Adresi                  |  |     1px #DCE3EE, padding 20px)
|  | [ @ | ornek@yyu.edu.tr        ] |  |  <- AppTextField (52px)
|  |                                 |  |
|  | Parola                          |  |  <- marginTop 16px
|  | [ * | ••••••••          (goz) ] |  |  <- AppTextField (obscureText toggle)
|  |                                 |  |
|  |                Sifremi Unuttum? |  |  <- Ghost link (#1D5EFF, 13px SemiBold)
|  |                                 |  |
|  | +-----------------------------+ |  |  <- marginTop 20px
|  | |          Giris Yap          | |  |  <- Primary Button (52px, #1D5EFF)
|  | +-----------------------------+ |  |
|  +---------------------------------+  |
|                                       |
|   Hesabin yok mu?  Kayit Ol           |  <- Alt sabit satir (#4E5D75 + #1D5EFF Bold)
+---------------------------------------+
```

### İstemci Tarafı Doğrulama & Güvenlik Kuralları (`.antigravityrules` Uyumlu)

| Alan | Doğrulama Kuralı | Hata Mesajı (Kullanıcı Dostu) |
| --- | --- | --- |
| **E-posta** | Boş olamaz, geçerli e-posta formatı (`@` ve alan adı), otomatik `trim()` | `"Lütfen geçerli bir e-posta adresi girin."` |
| **Parola** | Boş olamaz, en az `8` karakter | `"Parolanız en az 8 karakter olmalıdır."` |
| **Sunucu Hatası (`401` / Ağ)** | Teknik detay / stack trace / endpoint ASLA gösterilmez | `"E-posta veya parola hatalı. Bilgilerinizi kontrol edin."` / `"Bağlantı kurulamadı. İnternet bağlantınızı kontrol edin."` |

- **Oturum Saklama:** Başarılı giriş sonrası dönen JWT token'ları **yalnızca `SecureStorageService` (`flutter_secure_storage`)** içinde saklanır.
- **Klavye Davranışı:** `SingleChildScrollView` + `keyboardDismissBehavior: onDrag`; E-posta alanında `TextInputAction.next`, Parola alanında `TextInputAction.done` ile form gönderilebilir.

---

## 5. Ekran 4: Register (Kayıt Ol) Ekranı (`/register`)

### Amaç ve Hissiyat
Van YYÜ öğrencilerinin ve topluluk adaylarının yorulmadan, tek ekranda net doğrulamalarla üye kaydı oluşturmasını sağlamak.

### Görsel Düzen ve Ölçüler

```text
+---------------------------------------+
|  [<-]   [|] YYU TEKNOLOJI TOPLULUGU   |  <- Geri butonu (44x44) + kompakt wordmark
|                                       |
|  Aramiza Katil                        |  <- headlineLarge (26px Bold, #0B1F3A)
|  Etkinliklere katil, QR biletini al   |  <- bodyMedium (14px, #4E5D75)
|  ve topluluk duyurularini kacirma.    |
|                                       |
|  +---------------------------------+  |  <- Form Karti (#FFFFFF, radius 16px,
|  | Ad Soyad                        |  |     1px #DCE3EE, padding 20px)
|  | [ o | Adiniz Soyadiniz        ] |  |
|  |                                 |  |
|  | E-posta Adresi                  |  |  <- marginTop 14px
|  | [ @ | ad.soyad@yyu.edu.tr     ] |  |
|  |                                 |  |
|  | Bolum / Fakulte (Opsiyonel)     |  |  <- marginTop 14px (Dropdown/Input)
|  | [ # | Bilgisayar Muhendisligi ] |  |
|  |                                 |  |
|  | Parola                          |  |  <- marginTop 14px
|  | [ * | En az 8 karakter  (goz) ] |  |
|  | [====] [====] [----] Orta gucte |  |  <- PasswordStrengthBar
|  |                                 |  |
|  | Parola Tekrar                   |  |  <- marginTop 14px
|  | [ * | Parolayi tekrar girin   ] |  |
|  |                                 |  |
|  | [v] Topluluk uyelik kurallarini |  |  <- AppCheckbox (zorunlu)
|  |     ve aydinlatma metnini       |  |
|  |     okudum, onayliyorum.        |  |
|  |                                 |  |
|  | +-----------------------------+ |  |  <- marginTop 18px
|  | |          Kayit Ol           | |  |  <- Primary Button (52px, #1D5EFF)
|  | +-----------------------------+ |  |
|  +---------------------------------+  |
|                                       |
|  Zaten hesabin var mi?  Giris Yap     |  <- Alt link (#4E5D75 + #1D5EFF Bold)
+---------------------------------------+
```

### Form Alanları ve Doğrulama Kuralları

| Alan | Zorunlu mu? | Kural | Hata Mesajı |
| --- | --- | --- | --- |
| **Ad Soyad** | Evet | En az `3` karakter, en fazla `80` karakter | `"Lütfen adınızı ve soyadınızı girin (en az 3 karakter)."` |
| **E-posta Adresi** | Evet | Geçerli e-posta formatı (`trim` + lowercase) | `"Lütfen geçerli bir e-posta adresi girin."` |
| **Bölüm / Fakülte** | Hayır (Önerilen) | Serbest seçim veya maksimum `100` karakter | — |
| **Parola** | Evet | En az `8` karakter, en az `1` harf ve `1` rakam | `"Parola en az 8 karakter olmalı, harf ve rakam içermelidir."` |
| **Parola Tekrar** | Evet | Parola alanıyla birebir eşleşmeli | `"Parolalar birbiriyle eşleşmiyor."` |
| **KVKK / Üyelik Onayı** | Evet | İşaretli olmalı | `"Devam etmek için aydınlatma metnini onaylamalısınız."` |

---

## 6. Durum Matrisi (Tüm Auth Ekranları İçin)

| Durum | Görsel Davranış |
| --- | --- |
| **Idle (Varsayılan)** | Tüm alanlar etkileşimli, Primary buton aktif (`#1D5EFF`). |
| **Validation Error** | Yalnızca hatalı alan(lar) `#DC2626` kenarlık + altında `12px` kırmızı açıklama gösterir; ilk hatalı alana odaklanılır. |
| **Submitting (Loading)** | Buton içinde beyaz spinner görünür, tüm input'lar geçici olarak kilitlenir (çift istek engellenir). |
| **API Error** | Form kartının hemen üstünde `AppStatusBanner (error)` açılır; teknik sunucu ayrıntısı gösterilmez. |
| **Success** | Token `SecureStorageService`'e kaydedilir, GoRouter ile `/home` rotasına yönlendirilir (`context.go('/home')`). |
