# YYÜ Teknoloji Topluluğu Mobil Uygulaması (`yyu-teknoloji-mobil`)

Van Yüzüncü Yıl Üniversitesi (YYÜ) Teknoloji Topluluğu üyelerinin ve kampüsteki öğrencilerin topluluk etkinliklerini anlık takip edebileceği, bildirim alabileceği ve etkinliklere hızlı kayıt olabileceği çapraz platform (iOS & Android) mobil uygulamasıdır.

## 1. Proje Amacı ve Temel Modüller
- **Kimlik Doğrulama ve Üye Profili:** Öğrenci kayıt/giriş işlemleri, oturum yönetimi, katılım geçmişi ve üye komite bilgileri (ileride yoklamalar için QR üye kimlik kartı desteği).
- **Etkinlik ve Duyuru Akışı:** Hackathon, ideathon, eğitim ve topluluk buluşmalarının listelendiği dinamik ana akış ve detay sayfaları.
- **Tek Tıkla Etkinlik Başvurusu ve Takip:** Uygulama içinden etkinliklere kayıt olma ve başvuru durumunu görüntüleme.
- **Anlık Bildirimler (Push Notifications):** Yeni etkinlik duyuruları, başvuru sonuçları ve hatırlatmalar.
- **Ortak Backend Entegrasyonu:** Topluluk web platformu ile ortak merkezi REST API ve veritabanı altyapısını kullanır.

## 2. Proje Ekibi ve Görev Dağılımı
| Rol | İsim | Sorumluluk Alanı |
| --- | --- | --- |
| Proje Lideri & Siber Güvenlik / QA Tek Yetkilisi | Barış Someroğlu (`@barissomeroglu10`) | Genel koordinasyon, mimari onaylar, GitHub yönetimi, PR/Güvenlik/QA onayları |
| UI / UX Tasarımcısı | Esmanur Yıldız | Ekran akışları, alt navigasyon yapısı ve Figma bileşen kütüphanesi |
| Mobil Geliştirici (Mimari & Entegrasyon) | Ömer Erdem (`@omERdem555`) | Proje iskeleti, navigasyon, state management ve merkezi HTTP Client katmanı |
| Mobil Geliştirici (Kimlik & Profil) | Ahmet Can Doğmaz | Giriş/kayıt ekranları, oturum yönetimi, üye profili ve dijital üye kartı |
| Mobil Geliştirici (Etkinlik & Duyuru) | Deniz Bilici (`@bilicid533-hash`) | Ana akış, etkinlik detay/başvuru ekranları ve bildirim arayüzleri |
| Backend & API Geliştiricisi | Medine Akıncı (`@medineakinci1212-tech`) | Ortak REST API uç noktaları ve kimlik doğrulama token servisleri |
| Veritabanı Mimarı | Pulat Alemdar | Merkezi ilişkisel veritabanı şeması ve sorgu optimizasyonu |
| DevOps, Sunucu & Deployment | Bulut Sarıtaş (`@bulutsrttt`) | Mobil CI/CD süreçleri, otomatik analiz/build ve ortak sunucu altyapısı |

## 3. Çalışma Akışı ve Git Kuralları
- **Merkezi Pano:** Tüm görevler **YYÜ Teknoloji Topluluğu Yazılım Komitesi - Master Board** üzerinden takip edilir (`Backlog -> Todo -> In Progress -> In Review (PR) -> Done`).
- **Contract-First Geliştirme:** Mobil ekip, API sözleşmesindeki örnek JSON verileriyle paralel geliştirme yapar; backend uç noktaları hazır olduğunda gerçek servislere bağlanır.
- **Branch Stratejisi:** `main` branch'ine doğrudan push yapılmaz. Her geliştirme `feat/<modul-adi>` veya `fix/<hata-adi>` branch'inde yapılır.
- **Pull Request & Onay:** Her PR açıklamasında ilgili görev `Closes #<issue_no>` ile bağlanır ve `.github/CODEOWNERS` gereği `@barissomeroglu10` onayından geçer.

## 4. Güvenlik Standartları
- Ortam değişkenleri ve API anahtarları yalnızca `.env` dosyasında tutulur (kod içine gömülemez).
- Oturum token'ları (JWT) yalnızca şifreli güvenli depolamada (**Secure Storage / Keychain / Keystore**) saklanır.
- Form doğrulama (validation) eksiksiz uygulanır ve teknik hata detayları son kullanıcıya sızdırılmaz.
- Detaylı kurallar için [.antigravityrules](.antigravityrules) ve [yyu-teknoloji-mobil.txt](yyu-teknoloji-mobil.txt) dosyalarına bakınız.
