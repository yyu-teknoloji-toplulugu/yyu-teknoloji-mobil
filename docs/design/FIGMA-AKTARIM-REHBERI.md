# Figma Aktarım ve Gerçek Figma Dosyası Oluşturma Rehberi (Issue #4)

Bu rehber, bu klasörde hazırlanan tasarım çıktılarının (`design-tokens.json` ve `preview.html`) **gerçek bir Figma dosyasına (`.fig` / Figma Workspace)** en hızlı, temiz ve profesyonel şekilde nasıl aktarılacağını adım adım anlatır.

---

## 1. İki Aşamalı Gerçek Figma Dosyası Oluşturma Yöntemi

### Aşama A — Renk, Tipografi, Spacing ve Radius Token'larını Figma'ya İçe Aktarma

[`design-tokens.json`](design-tokens.json) dosyası **W3C Design Tokens / Tokens Studio** biçiminde hazırlanmıştır.

1. Figma'da yeni bir tasarım dosyası oluştur ve adını **`YYU Teknoloji Mobil — Design System & Core UI`** yap.
2. Figma'da **`Plugins → Manage plugins → Tokens Studio for Figma`** eklentisini aç.
3. Eklentide **New empty file** (veya **Load from JSON**) seçeneğini seç ve [`design-tokens.json`](design-tokens.json) içeriğini yapıştır/içe aktar.
4. Eklentinin altındaki **`Styles & Variables → Export styles & variables to Figma`** butonuna tıkla:
   - Tüm **Color** token'ları otomatik olarak **Figma Variables** (`brand/navy/*`, `brand/electric/*`, `brand/turquoise/*`, `neutral/*`, `semantic/*`) olur.
   - Tüm **Typography (`Inter`)** tanımları **Text Styles** olarak oluşur.
   - **Spacing** ve **Border Radius** değerleri **Number Variables** olarak Auto Layout ve Corner Radius alanlarına bağlanabilir.

> **Alternatif (Eklentisiz):** Figma'da `Variables` panelini açıp `DESIGN-SYSTEM.md` tablosundaki HEX kodlarını `Brand`, `Neutral` ve `Semantic` gruplarıyla manuel olarak da ekleyebilirsin (~5 dakika sürer).

---

### Aşama B — Tasarlanan Ekranları Otomatik Olarak Düzenlenebilir Figma Frame'lerine Çevirme

[`preview.html`](preview.html) dosyası, tüm ekranları tam olarak **`390 × 844 px`** mobil frame ölçülerinde ve Auto Layout uyumlu CSS Flexbox/Grid düzeniyle barındırır.

1. [`preview.html`](preview.html) dosyasını tarayıcıda aç ve üst çubuktaki **"Figma Frame Grid (390×844)"** görünümüne geç (bu görünüm Splash, Onboarding 1-2-3, Login, Register ve Bottom Navigation ekranlarını yan yana temiz 390×844 çerçeveler hâlinde dizer).
2. Figma içinde **`html.to.design`** eklentisini aç (veya Chrome eklentisi **`html.to.design`** ile açık sayfayı yakala).
   - **Seçenek 1 (Chrome eklentisi ile — en kolay):** Tarayıcıda `preview.html` açıkken `html.to.design` Chrome eklentisinden **"Capture current page"** diyerek `.h2d` dosyasını indir, ardından Figma'daki `html.to.design` eklentisine sürükleyip bırak.
   - **Seçenek 2 (Doğrudan dosya/URL ile):** `preview.html` dosyasını lokal sunucuda açıp (`npx serve docs/design` veya VS Code Live Server) URL'yi `html.to.design` eklentisine ver.
3. Aktarım tamamlandığında her ekran ayrı bir **Figma Frame (`390 × 844`)** olarak, metinleri (`Inter`), renkleri, butonları ve input alanları **tamamen düzenlenebilir katmanlar** hâlinde oluşur.
4. Ardından her ana bileşeni (`BrandWordmark`, `AppButton`, `AppTextField`, `AppCard`, `BottomNavBar`) seçip **`Ctrl + Alt + K` (Create Component)** ile Component Set hâline getir ve renklerini Aşama A'daki Figma Variables'a bağla.

---

### Aşama C — İsteğe Bağlı: Antigravity Figma Eklentisi (MCP) ile Doğrudan Figma Entegrasyonu

Antigravity Marketplace üzerindeki **Figma** eklentisini kurup Figma hesabına bağladığında:
- Tasarım dosyanı doğrudan Antigravity üzerinden okuyabilir,
- Bileşenleri **Code Connect** ile Flutter widget'larına (`lib/shared/widgets/`) eşleyebilir,
- Issue `#5` (Blog, QR, Bildirim & Profil ekranları) aşamasında aynı Design System üzerine doğrudan devam edebilirsin.

---

## 2. Önerilen Figma Sayfa (Page) Organizasyonu

Gerçek Figma dosyanı oluşturduğunda ekip arkadaşlarının (Ömer, Ahmet Can, Deniz, Barış) kolayca inceleyebilmesi için şu 5 sayfayı oluştur:

| Sayfa Adı | İçerik | İlgili Issue |
| --- | --- | --- |
| `00 — Kapak & Özet` | Proje adı (`YYÜ TEKNOLOJİ TOPLULUĞU`), sürüm, ekip rolleri, durum etiketi | Genel |
| `01 — Design System` | Renk paleti, `Inter` tipografi ölçeği, spacing/radius/shadow tablosu | **#4** |
| `02 — Components` | `BrandWordmark`, `AppButton`, `AppTextField`, `AppCard`, `StatusBanner`, `BottomNavBar` | **#4** |
| `03 — Core Flows (Auth)` | `Splash`, `Onboarding (1-2-3)`, `Login` (normal + hata), `Register` (normal + şifre gücü), akış okları | **#4 → #7** |
| `04 — App Screens (Sonraki)` | Ana Akış, Etkinlikler & QR Bilet, Blog/Makaleler, Bildirim Merkezi, Profil & Dijital QR Kart | **#5** |

---

## 3. Ekip Paylaşımı ve PR Teslim Kontrol Listesi (Issue #4)

1. Figma dosya paylaşım ayarını **"Anyone with the link can view"** (veya organizasyon üyeleri) olarak ayarla.
2. Issue `#4` ve açacağın Pull Request açıklamasına Figma bağlantısını ve `Closes #4` satırını ekle.
3. `.github/CODEOWNERS` gereği `@barissomeroglu10` incelemesi sonrasında `#1` (Ömer), `#5` (Esmanur) ve `#7` (Ahmet Can) için onaylı tasarım referansı hazır olur.
