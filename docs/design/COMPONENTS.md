# YYÜ Teknoloji Topluluğu — Temel UI Bileşen Kütüphanesi (Issue #4)

Bu belge, `lib/shared/widgets/` ve `lib/core/theme/` katmanlarında geliştirilecek yeniden kullanılabilir bileşenlerin görsel özelliklerini, ölçülerini ve durum (state) davranışlarını tanımlar. Tüm renk ve ölçü değerleri [`DESIGN-SYSTEM.md`](DESIGN-SYSTEM.md) ve [`design-tokens.json`](design-tokens.json) ile birebir aynıdır.

---

## 1. Marka Bileşeni (`BrandWordmark`)

Resmî bir amblem bulunmadığı için tüm ekranlarda yalnızca metin tabanlı kurumsal ifade kullanılır:

- **Tam İfade:** `YYÜ TEKNOLOJİ TOPLULUĞU`
- **Varyantlar:**
  1. **`BrandWordmark.heroDark` (Splash Ekranı):**
     - Üst satır rozet etiketi: `VAN YÜZÜNCÜ YIL ÜNİVERSİTESİ` (`11px`, SemiBold `600`, `#22D3E6`, letter-spacing `+1.8px`)
     - Ana satır 1: `YYÜ TEKNOLOJİ` (`30px`, ExtraBold `800`, `#FFFFFF`, letter-spacing `-0.4px`)
     - Ana satır 2: `TOPLULUĞU` (`22px`, Bold `700`, `#E8F0FF`, letter-spacing `+2.0px`)
     - Alt vurgu çizgisi: `56px × 3px`, `radius.full`, gradient `#1D5EFF → #00B8C9`
  2. **`BrandWordmark.authLight` (Onboarding, Login, Register):**
     - Yatay kompakt marka şeridi: sol yanında `4px × 20px` dikey gradient çubuk (`#1D5EFF → #00B8C9`), sağında `YYÜ TEKNOLOJİ TOPLULUĞU` (`13px`, Bold `700`, `#0B1F3A`, letter-spacing `+0.9px`)
  3. **`BrandWordmark.appBar` (Ana Ekran Üst Çubuk):**
     - `YYÜ TEKNOLOJİ` (`16px`, Bold `700`, `#0B1F3A`) + altında `TOPLULUĞU` (`10px`, SemiBold `600`, `#008694`, letter-spacing `+1.4px`)

---

## 2. Buton Bileşenleri (`AppButton`)

Tüm butonlar minimum **`48dp`** dokunma hedefi kuralını karşılar. Tam genişlikli (`width: double.infinity`) form butonları standart **`52px`**, kompakt/kart içi butonlar **`44px`** yüksekliğindedir.

### 2.1 Varyantlar ve Renk Değerleri

| Varyant | Zemin (Default) | Metin / İkon | Kenarlık | Basılı (Pressed) | Disabled | Kullanım |
| --- | --- | --- | --- | --- | --- | --- |
| **Primary (Elektrik Mavisi)** | `#1D5EFF` | `#FFFFFF` | Yok | `#1448CC` | Zemin `#DCE3EE`, Metin `#8B99AE` | Giriş Yap, Kayıt Ol, Etkinliğe Katıl, Başla |
| **Secondary (Kurumsal Lacivert)** | `#0B1F3A` | `#FFFFFF` | Yok | `#132E54` | Zemin `#DCE3EE`, Metin `#8B99AE` | QR Bileti Göster, ikincil güçlü aksiyon |
| **Turquoise Soft (Vurgulu)** | `#E0F9FC` | `#008694` | `1px #00B8C9` | `#CCF3F8` | Zemin `#EDF1F7`, Metin `#8B99AE` | Keşfet, filtre/hızlı aksiyon |
| **Outlined** | `#FFFFFF` | `#0B1F3A` | `1.5px #DCE3EE` | Zemin `#F6F8FB`, Border `#1D5EFF` | Zemin `#F6F8FB`, Metin `#8B99AE` | İptal, ikincil yönlendirme |
| **Ghost / Text** | `Transparent` | `#1D5EFF` | Yok | Zemin `#E8F0FF` | Metin `#8B99AE` | Atla, Şifremi Unuttum, Tümünü Gör |

### 2.2 Ölçü ve Durum Kuralları

- **Yükseklik:** Standart `52px`, Kompakt `44px`
- **Köşe Yuvarlaklığı:** `12px` (`radius.md`)
- **Yatay İç Boşluk:** `20px`
- **Tipografi:** `Inter` SemiBold `600`, `15px–16px` (`titleMedium` / `labelLarge`)
- **Gölge (yalnızca Primary):** `shadow.cta` (`0 8px 20px rgba(29, 94, 255, 0.24)`), Disabled durumda gölge kaldırılır.
- **Loading Durumu:** Metin yerine `20px × 20px` `CircularProgressIndicator` (`strokeWidth: 2.2`, Primary/Secondary üzerinde `#FFFFFF`, Outlined üzerinde `#1D5EFF`) gösterilir ve çift tıklamayı önlemek için buton pasif olur.

---

## 3. Input ve Form Bileşenleri (`AppTextField`)

`.antigravityrules` gereği tüm form alanları istemci tarafı doğrulama durumlarını açıkça gösterebilmelidir.

### 3.1 Yapı ve Ölçüler

- **Üst Etiket (`Label`):** Input'un hemen üzerinde (`8px` boşlukla), `Inter` SemiBold `600`, `14px`, `#0B1F3A` (yüzen label yerine sabit üst etiket kullanılır — mobilde tarama hızı ve okunabilirlik daha yüksektir).
- **Kutu Yüksekliği:** `52px`
- **Köşe Yuvarlaklığı:** `12px` (`radius.md`)
- **İç Boşluk:** Yatay `16px`, Dikey `14px`
- **Sol İkon (`prefixIcon`):** `20px`, varsayılan `#8B99AE`, odakta `#1D5EFF`, hatada `#DC2626`
- **Sağ İkon (`suffixIcon`):** Parola alanlarında göster/gizle göz ikonu (`44×44px` dokunma alanı), temizle ikonu veya doğrulandı ikonu (`#0F9D76`)
- **Yardımcı / Hata Metni:** Input'un `6px` altında, `Inter` Regular `400`, `12px` (`bodySmall`)

### 3.2 Durum Tablosu (States)

| Durum | Zemin | Kenarlık | Metin / Placeholder | Alt Mesaj |
| --- | --- | --- | --- | --- |
| **Default** | `#FFFFFF` | `1px #DCE3EE` | Değer `#0F172A`, Placeholder `#8B99AE` | Yardımcı not (`#4E5D75`) |
| **Focused (Odaklı)** | `#FFFFFF` | `1.5px #1D5EFF` + dış halka `3px rgba(29,94,255,0.12)` | `#0F172A` | Yardımcı not (`#4E5D75`) |
| **Error (Hata)** | `#FFFBFB` | `1.5px #DC2626` | `#0F172A` | Uyarı ikonu + Hata metni (`#B91C1C`) |
| **Success (Geçerli)** | `#FFFFFF` | `1.5px #0F9D76` | `#0F172A` | Onay ikonu (`#0F9D76`) |
| **Disabled** | `#EDF1F7` | `1px #DCE3EE` | `#8B99AE` | — |

### 3.3 Özel Form Bileşenleri

- **Parola Güç Göstergesi (`PasswordStrengthBar` — Register ekranı):**
  - 3 yatay segment (`height: 4px`, `gap: 6px`, `radius.full`):
    - Zayıf (`< 8` karakter veya tek tip): 1. segment `#DC2626` — etiket *"Zayıf şifre"* (`#B91C1C`)
    - Orta (`≥ 8` karakter + harf ve rakam): 2 segment `#D97706` — etiket *"Orta güçte"* (`#B45309`)
    - Güçlü (`≥ 8` karakter + büyük/küçük harf + rakam/sembol): 3 segment `#0F9D76` — etiket *"Güçlü şifre"* (`#0B7A5C`)
- **Onay Kutusu (`AppCheckbox`):**
  - `20×20px` kutu (`radius: 6px`), varsayılan `1.5px #C2CDDD`, seçili `#1D5EFF` zemin + `#FFFFFF` tik ikonu; metinle birlikte minimum `44px` dokunma yüksekliği.

---

## 4. Kart Bileşenleri (`AppCard`)

Açık gri (`#F6F8FB`) arka plan üzerinde saf beyaz (`#FFFFFF`) yüzeyler net görsel hiyerarşi oluşturur.

### 4.1 Temel Kart Standardı

| Özellik | Değer |
| --- | --- |
| **Zemin** | `#FFFFFF` |
| **Kenarlık** | `1px solid #DCE3EE` |
| **Köşe Yuvarlaklığı** | `16px` (`radius.lg`) |
| **İç Boşluk (`padding`)** | `16px` (`space.lg`) |
| **Gölge** | `shadow.sm` (`0 2px 8px rgba(11, 31, 58, 0.06)`) |
| **Kartlar Arası Boşluk** | `12px` (`space.md`) |

### 4.2 Kart Varyantları

1. **Etkinlik Kartı (`EventCard`):**
   - Üstte kategori rozeti (Turkuaz tint `#E0F9FC` / `#008694`) + tarih etiketi (`#4E5D75`)
   - Başlık (`titleMedium`, `#0B1F3A`, maks. 2 satır)
   - Meta satırı: Konum ve saat ikonları (`16px`, `#8B99AE`) + metin (`bodySmall`, `#4E5D75`)
   - Alt aksiyon satırı: Katılım durumu rozeti veya kompakt "Detay / Kayıt Ol" aksiyonu (`#1D5EFF`)
2. **Blog / Makale Kartı (`ArticleCard`):**
   - Sol/üstte kategori etiketi (`#E8F0FF` / `#1D5EFF`) + okuma süresi (`5 dk okuma`)
   - Başlık (`titleMedium`, `#0B1F3A`) ve 2 satırlık kısa özet (`bodyMedium`, `#4E5D75`)
   - Alt satır: Yazar adı ve yayın tarihi (`bodySmall`, `#8B99AE`)
3. **Vurgulu Hero / Duyuru Kartı (`FeaturedHeroCard`):**
   - Gradient zemin (`#071426 → #0B1F3A → #132E54`), `radius: 20px`
   - Üstte turkuaz rozet (`#22D3E6` metin, `rgba(34,211,230,0.14)` zemin)
   - Beyaz başlık + `#C2CDDD` açıklama + elektrik mavisi / beyaz aksiyon butonu

---

## 5. Rozetler, Chip'ler ve Geri Bildirim Bileşenleri

### 5.1 Kategori Chip'leri (`AppFilterChip`)
- Yükseklik: `36px`, yatay padding `14px`, `radius: 9999px` (`radius.full`)
- **Pasif:** Zemin `#FFFFFF`, kenarlık `1px #DCE3EE`, metin `#4E5D75` (`labelMedium`)
- **Aktif:** Zemin `#0B1F3A` (veya `#E8F0FF`), metin `#FFFFFF` (veya `#1D5EFF`), kenarlık yok

### 5.2 Güvenli Hata ve Bilgi Banner'ı (`AppStatusBanner`)
`.antigravityrules` Bölüm 2 (Güvenli Hata Yönetimi) gereği sunucudan gelen teknik hata ayrıntıları asla kullanıcıya gösterilmez; yalnızca kullanıcı dostu kısa mesajlar gösterilir:
- **Hata Banner'ı:** Zemin `#FEE2E2`, kenarlık `1px #FCA5A5`, ikon `#DC2626`, metin `#B91C1C`, `radius: 12px`, padding `12px 14px`
  - *Örnek mesaj:* `"E-posta veya parola hatalı. Lütfen bilgilerinizi kontrol edip tekrar deneyin."`
- **Bilgi Banner'ı:** Zemin `#E8F0FF`, kenarlık `1px #BFDBFE`, ikon `#1D5EFF`, metin `#1448CC`
- **Başarı Banner'ı:** Zemin `#E7F8F2`, kenarlık `1px #A7E6D1`, ikon `#0F9D76`, metin `#0B7A5C`

### 5.3 Boş Durum (`EmptyState`) ve Yükleniyor (`ShimmerCard`)
- **Boş Durum:** Ortalanmış `56×56px` yuvarlak ikon kabı (`#E8F0FF` zemin, `#1D5EFF` ikon) + `titleMedium` başlık (`#0B1F3A`) + 2 satırlık açıklama (`#4E5D75`) + opsiyonel kompakt aksiyon butonu.
- **Yükleniyor (Shimmer):** `#EDF1F7` taban ile `#F6F8FB` parlama geçişli kart iskeletleri (`radius: 16px`).
