# YYÜ Teknoloji Topluluğu — Mobil Design System (Issue #4)

Bu belge, **Van Yüzüncü Yıl Üniversitesi Teknoloji Topluluğu** Flutter mobil uygulaması (`yyu-teknoloji-mobil`) için kurumsal kimliğe uygun **Tasarım Sistemi (Design System)** standartlarını tanımlar.

Tüm tasarım kararları aşağıdaki proje kurallarıyla birebir uyumludur:
- **Teknoloji Yığını:** Flutter (Material 3), `Inter` yazı tipi, GoRouter (`ShellRoute`), Riverpod
- **Marka Kimliği:** Henüz resmî bir amblem/logo bulunmadığı için tüm ekranlarda yalnızca metin tabanlı **`YYÜ TEKNOLOJİ TOPLULUĞU`** wordmark'ı kullanılır (uydurma veya geçici amblem kullanılmaz).
- **Görsel Dil:** Lacivert (kurumsal güven), Elektrik Mavisi (modern teknoloji ve aksiyon), Turkuaz (gençlik ve dinamik vurgu), Saf Beyaz ve Açık Gri (temiz, ferah okunabilirlik).
- **Eşlik Eden Token Dosyası:** [`design-tokens.json`](design-tokens.json) (Figma Variables / Tokens Studio ve Flutter ile uyumlu tek doğruluk kaynağı).

---

## 1. Marka İfadesi (Wordmark Kuralları)

Resmî topluluk logosu kesinleşene kadar marka gösterimi yalnızca **tipografik wordmark** olarak uygulanır:

| Kullanım Alanı | Metin Biçimi | Yazı Tipi & Ağırlık | Renk |
| --- | --- | --- | --- |
| **Splash Ekranı** | `YYÜ` (üst rozet satırı) + `TEKNOLOJİ TOPLULUĞU` | `Inter` Bold (700) / ExtraBold (800), büyük harf, `+1.2px` letter-spacing | `#FFFFFF` + `#22D3E6` ince vurgu çizgisi |
| **Login / Register Üst Alan** | `YYÜ TEKNOLOJİ TOPLULUĞU` | `Inter` Bold (700), `13px`, letter-spacing `+1.0px` | `#0B1F3A` (veya `#1D5EFF` aksanlı pill) |
| **AppBar / Ana Akış** | `YYÜ Teknoloji` (kompakt) veya `YYÜ TEKNOLOJİ TOPLULUĞU` | `Inter` Bold (700), `16px`, letter-spacing `-0.2px` | `#0B1F3A` |

> **Kural:** Resmî logo teslim edildiğinde yalnızca bu wordmark bileşeni (`BrandWordmark`) tek bir yerden güncellenecektir.

---

## 2. Renk Paleti (HEX & Flutter Eşleşmesi)

### 2.1 Marka Renkleri (Lacivert, Elektrik Mavisi, Turkuaz)

| Token Adı | Rol / Kullanım Alanı | HEX | Flutter `Color` | Kontrast Notu |
| --- | --- | --- | --- | --- |
| `brand.navy.950` | En koyu lacivert (Splash gradient alt tonu) | `#071426` | `Color(0xFF071426)` | Beyaz metin: `18.3:1` (AAA) |
| `brand.navy.900` | **Ana Kurumsal Lacivert** (Başlıklar, koyu yüzeyler, koyu CTA) | `#0B1F3A` | `Color(0xFF0B1F3A)` | Beyaz metin: `16.0:1` (AAA) |
| `brand.navy.800` | İkincil lacivert (Pressed/hover koyu yüzey) | `#132E54` | `Color(0xFF132E54)` | Beyaz metin: `13.4:1` (AAA) |
| `brand.navy.700` | Orta lacivert (İkincil koyu vurgu) | `#1E4175` | `Color(0xFF1E4175)` | Beyaz metin: `10.1:1` (AAA) |
| `brand.navy.100` | Açık lacivert tint (Rozet, kategori etiketi zemini) | `#E6EDF7` | `Color(0xFFE6EDF7)` | `#0B1F3A` metinle yüksek kontrast |
| `brand.navy.50` | Ultra açık lacivert yüzey | `#F2F6FC` | `Color(0xFFF2F6FC)` | Kart içi vurgulama |
| `brand.electric.700` | Koyu elektrik mavisi (Primary buton basılı/pressed) | `#1448CC` | `Color(0xFF1448CC)` | Beyaz metin: `7.3:1` (AAA) |
| `brand.electric.600` | **Ana Elektrik Mavisi** (Primary CTA, aktif tab, focus border, link) | `#1D5EFF` | `Color(0xFF1D5EFF)` | Beyaz metin: `5.0:1` (AA) |
| `brand.electric.500` | Parlak elektrik mavisi (Hover, ikon aksanı) | `#3B76FF` | `Color(0xFF3B76FF)` | Büyük metin & ikon |
| `brand.electric.100` | Açık elektrik mavisi (Aktif Bottom Nav pill, seçili chip) | `#E8F0FF` | `Color(0xFFE8F0FF)` | `#1D5EFF` / `#0B1F3A` metinle |
| `brand.electric.50` | Çok açık elektrik mavisi (Vurgulu bilgi alanı) | `#F3F7FF` | `Color(0xFFF3F7FF)` | Hafif bilgi kutuları |
| `brand.turquoise.700` | **Metin-Güvenli Koyu Turkuaz** (Açık zeminde turkuaz metin/ikon) | `#008694` | `Color(0xFF008694)` | Beyaz zemin üstü: `4.5:1` (AA) |
| `brand.turquoise.500` | **Ana Turkuaz** (İkincil vurgu, progress bar, teknoloji aksanı) | `#00B8C9` | `Color(0xFF00B8C9)` | İkon, border, gradient |
| `brand.turquoise.400` | Parlak turkuaz (Koyu lacivert Splash zemininde vurgu) | `#22D3E6` | `Color(0xFF22D3E6)` | `#0B1F3A` üstü: `9.1:1` (AAA) |
| `brand.turquoise.100` | Açık turkuaz tint (Rozet / yeni etkinlik etiketi zemini) | `#E0F9FC` | `Color(0xFFE0F9FC)` | `#008694` metinle |
| `brand.turquoise.50` | Ultra açık turkuaz yüzey | `#F0FCFD` | `Color(0xFFF0FCFD)` | Hafif vurgu alanı |

### 2.2 Nötr Renkler (Beyaz & Açık Gri Yüzeyler + Metin Hiyerarşisi)

| Token Adı | Rol / Kullanım Alanı | HEX | Flutter `Color` |
| --- | --- | --- | --- |
| `neutral.white` | **Saf Beyaz** (Kart, input, Bottom Nav, AppBar yüzeyi) | `#FFFFFF` | `Color(0xFFFFFFFF)` |
| `neutral.gray.50` | **Ana Arka Plan** (Scaffold / sayfa zemini — soğuk açık gri) | `#F6F8FB` | `Color(0xFFF6F8FB)` |
| `neutral.gray.100` | İkincil yüzey (Pasif chip, arama çubuğu, shimmer tabanı) | `#EDF1F7` | `Color(0xFFEDF1F7)` |
| `neutral.gray.200` | Kenarlık & ayırıcı çizgi (Card border, input border, Divider) | `#DCE3EE` | `Color(0xFFDCE3EE)` |
| `neutral.gray.300` | Pasif kenarlık, pasif slider noktası, disabled yüzey kenarı | `#C2CDDD` | `Color(0xFFC2CDDD)` |
| `neutral.gray.400` | Placeholder metni, pasif ikonlar, yardımcı ikonlar | `#8B99AE` | `Color(0xFF8B99AE)` |
| `neutral.gray.600` | **İkincil Metin** (Alt başlıklar, tarih, açıklamalar) | `#4E5D75` | `Color(0xFF4E5D75)` |
| `neutral.gray.900` | **Birincil Metin** (Ana gövde metni, form değerleri) | `#0F172A` | `Color(0xFF0F172A)` |

### 2.3 Semantik (Durum) Renkleri

| Durum | Ana / İkon HEX | Metin HEX | Zemin (Soft) HEX | Kenarlık HEX | Kullanım |
| --- | --- | --- | --- | --- | --- |
| **Success (Başarı)** | `#0F9D76` | `#0B7A5C` | `#E7F8F2` | `#A7E6D1` | Kayıt başarılı, güçlü şifre, katılım onaylandı |
| **Warning (Uyarı)** | `#D97706` | `#B45309` | `#FEF3C7` | `#FCD34D` | Orta şifre gücü, kontenjan uyarısı |
| **Error (Hata)** | `#DC2626` | `#B91C1C` | `#FEE2E2` | `#FCA5A5` | Form doğrulama hatası, giriş hatası, bildirim rozeti |
| **Info (Bilgi)** | `#1D5EFF` | `#1448CC` | `#E8F0FF` | `#BFDBFE` | Bilgilendirme banner'ı, ipuçları |

### 2.4 Gradient Tanımları

| Token Adı | Tanım | Kullanım |
| --- | --- | --- |
| `gradient.brandHero` | `135°`: `#071426` (0%) → `#0B1F3A` (55%) → `#132E54` (100%) | Splash ekranı ve gelecekteki Dijital QR Kartı |
| `gradient.brandAccent` | `90°`: `#1D5EFF` (0%) → `#00B8C9` (100%) | İnce marka çizgisi, progress göstergesi, aktif vurgu çubuğu |

---

## 3. Tipografi Sistemi (`Inter`)

Uygulamanın tüm ekranlarında tek yazı tipi ailesi olarak **`Inter`** kullanılır (Flutter'da `google_fonts` paketi veya yerel `assets/fonts/Inter-*.ttf` ile).

| Token | Flutter `TextTheme` | Boyut | Satır Yük. | Oran | Ağırlık | Harf Aralığı | Kullanım Alanı |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `display.large` | `displayLarge` | `32px` | `40px` | `1.25` | `700` (Bold) | `-0.6px` | Splash başlık, büyük hero vurgu |
| `headline.large` | `headlineLarge` | `26px` | `34px` | `1.31` | `700` (Bold) | `-0.4px` | Onboarding, Login, Register ana başlığı |
| `headline.medium` | `headlineMedium` | `22px` | `30px` | `1.36` | `600` (SemiBold) | `-0.3px` | Ekran başlıkları, modal başlığı |
| `title.large` | `titleLarge` | `18px` | `26px` | `1.44` | `600` (SemiBold) | `-0.2px` | AppBar başlığı, bölüm başlıkları |
| `title.medium` | `titleMedium` | `16px` | `24px` | `1.50` | `600` (SemiBold) | `-0.1px` | Kart başlıkları, ana buton metni |
| `body.large` | `bodyLarge` | `16px` | `24px` | `1.50` | `400` (Regular) | `0px` | Input değeri, ana açıklama paragrafı |
| `body.medium` | `bodyMedium` | `14px` | `20px` | `1.43` | `400` (Regular) | `0px` | Kart özet metni, alt başlık açıklamaları |
| `body.small` | `bodySmall` | `12px` | `18px` | `1.50` | `400` (Regular) | `+0.1px` | Yardımcı metin, form hata açıklaması, tarih |
| `label.large` | `labelLarge` | `14px` | `20px` | `1.43` | `600` (SemiBold) | `+0.1px` | Form etiketi (label), metin linkleri, sekme |
| `label.medium` | `labelMedium` | `12px` | `16px` | `1.33` | `600` (SemiBold) | `+0.2px` | Chip, kategori rozeti, durum etiketi |
| `label.small` | `labelSmall` | `11px` | `14px` | `1.27` | `500` (Medium) | `+0.2px` | Bottom Navigation etiketi, mini üst başlık |

---

## 4. Spacing (Boşluk), Grid, Köşe Yuvarlaklığı ve Gölge

### 4.1 Spacing Ölçeği (4pt Tabanlı)

| Token | Değer | Kullanım |
| --- | --- | --- |
| `space.xs` | `4px` | İkon-etiket mikro boşluk, etiket-rozet aralığı |
| `space.sm` | `8px` | Form etiketi ile input arası, chip'ler arası |
| `space.md` | `12px` | Kart içi öğeler arası, dikey liste elemanları |
| `space.lg` | `16px` | Standart kart iç boşluğu (`padding`), inputlar arası boşluk |
| `space.xl` | `20px` | **Standart ekran yatay kenar boşluğu** (sol/sağ margin) |
| `space.2xl` | `24px` | Bölümler arası boşluk, form başlığı ile form arası |
| `space.3xl` | `32px` | Büyük bölüm ayrımı, buton grubu üst boşluğu |
| `space.4xl` | `40px` | Auth ekran üst marka boşluğu |
| `space.5xl` | `48px` | Minimum dokunma alanı yüksekliği / büyük dikey ayrım |

### 4.2 Mobil Grid Standardı (Figma & Flutter)

| Özellik | Değer |
| --- | --- |
| **Referans Frame Boyutu** | `390 × 844 px` (iPhone 14/15 & modern Android oranı) |
| **Kolon Sayısı** | `4 kolon` (Stretch) |
| **Yatay Kenar Boşluğu (Margin)** | `20px` |
| **Kolon Aralığı (Gutter)** | `12px` |
| **Minimum Dokunma Hedefi** | `48 × 48 dp` (erişilebilirlik zorunluluğu) |
| **Safe Area** | Üst Status Bar (`44–54px`), Alt Home Indicator (`20–34px`) |

### 4.3 Border Radius (Köşe Yuvarlaklığı)

| Token | Değer | Kullanım |
| --- | --- | --- |
| `radius.xs` | `6px` | Küçük durum rozeti, checkbox köşesi |
| `radius.sm` | `8px` | Mini etiket, tooltip |
| `radius.md` | `12px` | **Butonlar, TextField (Input) alanları, hata banner'ı** |
| `radius.lg` | `16px` | **Standart kartlar, bilgi kutuları, etkinlik/blog kartı** |
| `radius.xl` | `20px` | Öne çıkan hero kartı, alt sheet üst köşeleri |
| `radius.2xl` | `24px` | Modal pencereler, Onboarding görsel kartı |
| `radius.full` | `9999px` | Pill buton, kategori chip, avatar, aktif nav pill, bildirim rozeti |

### 4.4 Elevation & Gölgeler

Beyaz ve açık gri yüzeyler arasındaki ayrım öncelikle **1px `#DCE3EE` kenarlık** + **çok yumuşak lacivert-bazlı gölge** ile sağlanır (ağır siyah gölgeler kullanılmaz):

| Token | CSS / Figma Değeri | Kullanım |
| --- | --- | --- |
| `shadow.none` | Yok | Düz yüzeyler, inputlar |
| `shadow.sm` | `X:0 Y:2 Blur:8 Spread:0` `#0B1F3A` (`%6`) | Standart kartlar |
| `shadow.md` | `X:0 Y:6 Blur:20 Spread:0` `#0B1F3A` (`%8`) | Öne çıkan kartlar, dropdown, dialog |
| `shadow.nav` | `X:0 Y:-4 Blur:16 Spread:0` `#0B1F3A` (`%6`) | Bottom Navigation üst ayırıcı gölge |
| `shadow.cta` | `X:0 Y:8 Blur:20 Spread:0` `#1D5EFF` (`%24`) | Primary CTA buton vurgusu |

---

## 5. İlgili Tasarım Belgeleri

- **Token JSON:** [`design-tokens.json`](design-tokens.json)
- **Bileşen Kütüphanesi:** [`COMPONENTS.md`](COMPONENTS.md)
- **Bottom Navigation & Rotalar:** [`NAVIGATION.md`](NAVIGATION.md)
- **Splash, Onboarding, Login & Register Ekranları:** [`CORE-SCREENS.md`](CORE-SCREENS.md)
- **Flutter Ekibi Handoff Rehberi:** [`FLUTTER-HANDOFF.md`](FLUTTER-HANDOFF.md)
- **Figma Aktarım ve Dosya Oluşturma Rehberi:** [`FIGMA-AKTARIM-REHBERI.md`](FIGMA-AKTARIM-REHBERI.md)
- **İnteraktif Görsel Önizleme:** [`preview.html`](preview.html)
