# YYÜ Teknoloji Topluluğu — Bottom Navigation & Navigasyon Mimarisi (Issue #4)

Bu belge, GoRouter (`StatefulShellRoute.indexedStack`) yapısına uygun **4 sekmeli alt navigasyon çubuğu** tasarımını, **Ana Ekran üst çubuğundaki (AppBar) ayrı Bildirim ikonu** yerleşimini ve rota eşleştirmelerini tanımlar.

---

## 1. Alt Navigasyon Sekme Yapısı (4 Ana Sekme)

Alt navigasyon çubuğu **yalnızca 4 ana sekmeden** oluşur; beşinci bir sekme eklenmez:

| Sıra | Sekme Adı | Alt Bar Etiketi | GoRouter Yolu | İkon (Pasif / Aktif) | Sorumlu Modül |
| --- | --- | --- | --- | --- | --- |
| **1** | **Ana Akış** | `Ana Akış` | `/home` | `home_outlined` / `home_rounded` | `features/home` |
| **2** | **Etkinlikler** | `Etkinlikler` | `/events` | `calendar_today_outlined` / `calendar_month_rounded` | `features/events` |
| **3** | **Blog / Makaleler** | `Blog/Makaleler` | `/blog` | `article_outlined` / `article_rounded` | `features/blog` |
| **4** | **Profil** | `Profil` | `/profile` | `person_outline_rounded` / `person_rounded` | `features/profile` |

> **Ergonomi Avantajı:** 4 sekme düzeninde 390px genişliğindeki bir ekranda her sekme **`97.5 px`** yatay alana sahip olur. Bu sayede `Blog/Makaleler` etiketi taşma (`overflow`) olmadan net biçimde okunur ve alt bar sade, ferah kalır.

---

## 2. Üst Çubuk (AppBar) Bildirim İkonu (`NotificationIconButton`)

**Bildirim** akışı alt navigasyonda 5. bir sekme olarak değil, **Ana Akış ekranının üst sağ bölümünde ayrı bir ikon butonu** olarak konumlandırılır (tutarlılık için diğer ana sekmelerin üst çubuğundan da erişilebilir):

| Özellik | Değer |
| --- | --- |
| **Konum** | Ana ekran üst çubuğu (`AppBar.actions`), sağ kenardan `20px` içeride |
| **Dokunma Hedefi** | Minimum `44 × 44 px` (görsel kutu `40 × 40 px`, `radius: 12px`) |
| **Kutu Stili** | Zemin `#F6F8FB`, kenarlık `1px solid #DCE3EE`, basılı durumda `#E8F0FF` |
| **İkon** | `notifications_outlined` (`22 × 22 px`), renk `#0B1F3A` (Kurumsal Lacivert) |
| **Okunmamış Rozet (`NotificationBadge`)** | İkon kutusunun sağ üst köşesi (`top: -4px`, `right: -4px`); min. `18 × 18 px`, `radius: 9999px`, zemin `#DC2626`, kenarlık `1.5px solid #FFFFFF`, metin `#FFFFFF` (`Inter` Bold `10px`) |
| **Hedef Rota** | Tıklandığında `context.push('/notifications')` ile **Bildirim Merkezi** ekranı açılır (üstte geri butonu bulunur, alt navigasyon gizlenir) |

---

## 3. Bottom Navigation Görsel Özellikleri ve Ölçüler

| Özellik | Değer |
| --- | --- |
| **Sekme Sayısı** | **4** (`Ana Akış`, `Etkinlikler`, `Blog/Makaleler`, `Profil`) |
| **İçerik Yüksekliği** | `68px` (+ cihaz alt Safe Area boşluğu: iOS ~`20–34px`, Android ~`0–16px`) |
| **Arka Plan Rengi** | `#FFFFFF` (Saf Beyaz) |
| **Üst Kenarlık** | `1px solid #DCE3EE` |
| **Üst Gölge** | `shadow.nav` (`0 -4px 16px rgba(11, 31, 58, 0.06)`) |
| **İkon Boyutu** | `24 × 24 px` |
| **Aktif İkon Pill (Hap) Zemini** | `56 × 30 px`, `radius: 9999px`, `#E8F0FF` |
| **Aktif İkon Rengi** | `#1D5EFF` (Elektrik Mavisi) |
| **Aktif Etiket Stili** | `Inter` SemiBold `600`, `11px`, `#1D5EFF`, `maxLines: 1` |
| **Pasif İkon Rengi** | `#8B99AE` (`neutral.gray.400`) |
| **Pasif Etiket Stili** | `Inter` Medium `500`, `11px`, `#8B99AE`, `maxLines: 1` |
| **İkon – Etiket Aralığı** | `4px` (`space.xs`) |
| **Dokunma Alanı (Sekme Başına)** | Eşit genişlik (`screenWidth / 4`, 390px ekranda `97.5 × 68 px`) |

---

## 4. ASCII Yerleşim Şeması (390px Genişlik)

### Üst Bar (Ana Akış)
```text
+-------------------------------------------------------------------+
|  YYÜ TEKNOLOJİ                                          [ 🔔(3) ] |
|  TOPLULUĞU (#008694)                                    40x40 btn |
+-------------------------------------------------------------------+
```

### Alt Navigasyon Çubuğu (4 Sekme)
```text
+-------------------------------------------------------------------+
| 1px solid #DCE3EE                                                 |
|                                                                   |
|    [  ⌂  ]          📅               📄                👤          |
|   Ana Akış      Etkinlikler    Blog/Makaleler        Profil       |
|   (#1D5EFF)      (#8B99AE)        (#8B99AE)         (#8B99AE)     |
|                                                                   |
|                      [  Home Indicator  ]                         |
+-------------------------------------------------------------------+
  ^ Aktif sekme: #E8F0FF pill (56x30px) + dolu ikon + SemiBold 11px
```

---

## 5. Görünürlük ve GoRouter Geçiş Kuralları

| Ekran Grubu | Rotalar | Bottom Navigation Görünür mü? |
| --- | --- | --- |
| **Başlangıç & Kimlik Doğrulama** | `/splash`, `/onboarding`, `/login`, `/register` | **Hayır** (Tam ekran odaklı deneyim) |
| **Ana Sekme Ekranları (`ShellRoute`)** | `/home`, `/events`, `/blog`, `/profile` | **Evet — 4 Sekme** (`StatefulShellRoute.indexedStack`) |
| **Bildirim & Detay Ekranları** | `/notifications`, `/events/:id`, `/events/:id/qr-ticket`, `/blog/:slug`, `/profile/qr-card` | **Hayır** (Üstte geri tuşu olan odaklı ekran) |

### Etkileşim Kuralları
1. **Aktif sekmeye tekrar dokunma:** İlgili sekmenin liste ekranı en üste yumuşakça kaydırılır (`scrollToTop`).
2. **Sekmeler arası geçiş:** `StatefulShellRoute.indexedStack` sayesinde kullanıcının `Ana Akış` veya `Blog/Makaleler` ekranındaki kaydırma konumu ve filtre seçimi kaybolmaz.
3. **Bildirim ikonu etkileşimi:** Üst bardaki çan ikonuna dokunulduğunda `/notifications` ekranı açılır; geri tuşuna basıldığında kullanıcı önceki aktif sekmesine geri döner.
4. **Erişilebilirlik (`Semantics`):** Alt sekmeler `"Ana Akış, sekme 1 / 4"` biçiminde, üst bardaki bildirim butonu ise `"Bildirimler, 3 okunmamış"` biçiminde semantik etiket taşır.
