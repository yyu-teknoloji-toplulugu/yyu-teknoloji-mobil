import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/app_models.dart';
import '../widgets/tech_visual_banner.dart';

/// Örnek aktif üye profili (Mock Contract-First veri).
final memberProfileProvider = Provider<MemberProfileModel>((ref) {
  return const MemberProfileModel(
    fullName: 'Zeynep Karahan',
    email: 'zeynep.karahan@yyu.edu.tr',
    studentNumber: '20241301048',
    department: 'Bilgisayar Mühendisliği',
    gradeLabel: '3. Sınıf',
    faculty: 'Mühendislik Fakültesi',
    committee: 'Yazılım Geliştirme Komitesi',
    roleLabel: 'Aktif Topluluk Üyesi',
    memberSince: 'Ekim 2024',
    membershipCode: 'YYU-TEK-2026-0418',
    memberQrToken: 'yyu_mbr_6c2e9a4f8b1d5e7a3c0f9b4d2e8a1c6f',
    isActive: true,
  );
});

/// Ana akış öne çıkan duyuru ve haber slider verileri.
final featuredAnnouncementsProvider = Provider<List<AnnouncementModel>>((ref) {
  return const [
    AnnouncementModel(
      id: 'ann-1',
      tag: 'ÖNE ÇIKAN HACKATHON',
      title: 'Van YYÜ Yapay Zeka & Mobil Hackathon 2026',
      subtitle:
          '36 saatlik kodlama maratonu, mentorluk seansları ve büyük ödüller için son kontenjanlar.',
      dateLabel: '26 Aralık 2026 • Zeve Kampüsü',
      ctaLabel: 'Etkinliği İncele',
      targetRoute: '/events/evt-hackathon-2026',
      visualTheme: TechVisualTheme.navyElectric,
      iconKey: 'hackathon',
    ),
    AnnouncementModel(
      id: 'ann-2',
      tag: 'UYGULAMALI ATÖLYE',
      title: 'Flutter & Riverpod ile Modern Mobil Mimari',
      subtitle:
          'Sıfırdan modüler Flutter projesi kurulumu, GoRouter ve Clean Architecture pratiği.',
      dateLabel: '29 Aralık 2026 • Bilgisayar Müh. Lab-2',
      ctaLabel: 'Tek Tıkla Kayıt Ol',
      targetRoute: '/events/evt-flutter-atolye',
      visualTheme: TechVisualTheme.navyTurquoise,
      iconKey: 'flutter',
    ),
    AnnouncementModel(
      id: 'ann-3',
      tag: 'TOPLULUK HABERİ',
      title: 'Bahar Dönemi Komite Başvuruları Başladı',
      subtitle:
          'Yazılım, Yapay Zeka, Siber Güvenlik ve Tasarım komitelerinde aktif rol almak ister misin?',
      dateLabel: '15 Aralık 2026 • Duyuru',
      ctaLabel: 'Haberi Oku',
      targetRoute: '/blog/yyu-bahar-komite-basvurulari',
      visualTheme: TechVisualTheme.indigoCyan,
      iconKey: 'news',
    ),
  ];
});

/// Etkinlikler ve kullanıcı kayıt/QR durumlarını yöneten Notifier.
class EventsNotifier extends StateNotifier<List<EventModel>> {
  EventsNotifier() : super(_initialEvents);

  static String _generateCryptographicQrToken() {
    final random = Random.secure();
    const chars = '0123456789abcdef';
    final hex = List.generate(
      32,
      (_) => chars[random.nextInt(chars.length)],
    ).join();
    return 'yyu_evt_$hex';
  }

  /// Etkinliğe tek tıkla kayıt olur ve kriptografik QR token üretir.
  EventModel? registerForEvent(String eventId) {
    EventModel? updatedEvent;
    state = [
      for (final event in state)
        if (event.id == eventId &&
            event.status == EventRegistrationStatus.open &&
            !event.isFull)
          () {
            updatedEvent = event.copyWith(
              registeredCount: event.registeredCount + 1,
              status: EventRegistrationStatus.registered,
              qrToken: _generateCryptographicQrToken(),
              registeredAtLabel: 'Az önce kaydedildi',
            );
            return updatedEvent!;
          }()
        else
          event,
    ];
    return updatedEvent;
  }

  /// Yaklaşan etkinlik kaydını iptal eder.
  void cancelRegistration(String eventId) {
    state = [
      for (final event in state)
        if (event.id == eventId &&
            event.status == EventRegistrationStatus.registered &&
            !event.isPast)
          event.copyWith(
            registeredCount: (event.registeredCount - 1).clamp(0, event.quota),
            status: EventRegistrationStatus.open,
            clearQrToken: true,
          )
        else
          event,
    ];
  }

  /// Demo amaçlı: QR bilet ekranında 'Kayıtlı' <-> 'Katıldı' geçişini simüle eder.
  void toggleDemoCheckInStatus(String eventId) {
    state = [
      for (final event in state)
        if (event.id == eventId && event.hasTicket)
          event.copyWith(
            status: event.status == EventRegistrationStatus.registered
                ? EventRegistrationStatus.attended
                : EventRegistrationStatus.registered,
          )
        else
          event,
    ];
  }

  static const List<EventModel> _initialEvents = [
    EventModel(
      id: 'evt-hackathon-2026',
      title: 'Van YYÜ Yapay Zeka & Mobil Hackathon 2026',
      category: 'Hackathon',
      shortDescription:
          'Kampüs ve şehir problemlerine yapay zeka destekli mobil çözümler geliştireceğimiz 36 saatlik maraton.',
      description:
          'YYÜ Teknoloji Topluluğu tarafından düzenlenen yılın en büyük hackathon etkinliğinde 3-4 kişilik ekiplerle 36 saat boyunca ürün geliştiriyoruz. Etkinlik süresince sektör mentorları, teknik atölyeler, ikramlar ve dereceye giren takımlara özel teknoloji ödülleri sizleri bekliyor.',
      dateLabel: '26 Aralık 2026',
      timeLabel: '09:30 - 18:00',
      location: 'Mühendislik Fak. İnovasyon Merkezi',
      locationDetail: 'Zeve Kampüsü, Mühendislik Fakültesi B Blok Zemin Kat',
      organizer: 'Yazılım & Yapay Zeka Komitesi',
      speaker: 'Barış Someroğlu & Sektör Mentorları',
      registeredCount: 46,
      quota: 50,
      status: EventRegistrationStatus.registered,
      isPast: false,
      visualTheme: TechVisualTheme.navyElectric,
      iconKey: 'hackathon',
      qrToken: 'yyu_evt_9f4c2a8b7d1e6f03a5c8b2d4e9f1a7c3',
      registeredAtLabel: '14 Aralık 2026 • 19:20',
      highlights: [
        'Gerçek kampüs senaryoları üzerine 36 saatlik proje geliştirme',
        'Flutter, NestJS ve LLM API uzmanlarıyla birebir mentorluk',
        'Tüm katılımcılara dijital katılım sertifikası ve topluluk kiti',
      ],
      schedule: [
        EventScheduleItem(time: '09:30', title: 'QR Bilet Check-in ve Kahvaltı'),
        EventScheduleItem(time: '10:30', title: 'Açılış Konuşması ve Tema Duyurusu'),
        EventScheduleItem(time: '12:00', title: 'Kodlama Maratonu Başlangıcı'),
        EventScheduleItem(time: '16:30', title: 'Jüri Sunumları ve Ödül Töreni'),
      ],
    ),
    EventModel(
      id: 'evt-flutter-atolye',
      title: 'Flutter & Riverpod ile Modern Mobil Mimari',
      category: 'Eğitim',
      shortDescription:
          'Feature-First klasör yapısı, GoRouter, Riverpod ve Material 3 tasarım sistemiyle üretime hazır uygulama geliştirme.',
      description:
          'Mobil uygulama geliştirme ekibimizle birlikte sıfırdan ölçeklenebilir bir Flutter uygulamasının nasıl kurgulandığını canlı kodlama eşliğinde öğreniyoruz. Kendi bilgisayarınızı getirmeniz önerilir; başlangıç ve orta seviye tüm öğrencilere açıktır.',
      dateLabel: '29 Aralık 2026',
      timeLabel: '14:00 - 17:00',
      location: 'Bilgisayar Müh. Lab-2',
      locationDetail: 'Mühendislik Fakültesi A Blok, 2. Kat Laboratuvar 2',
      organizer: 'Mobil Uygulama Ekibi',
      speaker: 'Ömer Erdem & Deniz Bilici',
      registeredCount: 28,
      quota: 40,
      status: EventRegistrationStatus.open,
      isPast: false,
      visualTheme: TechVisualTheme.navyTurquoise,
      iconKey: 'flutter',
      highlights: [
        'Feature-First modüler klasör mimarisi ve temiz kod standartları',
        'Riverpod ile reaktif state yönetimi ve GoRouter ShellRoute',
        'Uygulamalı mini proje ve GitHub PR inceleme pratiği',
      ],
      schedule: [
        EventScheduleItem(time: '14:00', title: 'Giriş ve Kurulum Kontrolü'),
        EventScheduleItem(time: '14:30', title: 'Tema Tokenları & Ortak Bileşenler'),
        EventScheduleItem(time: '15:45', title: 'Riverpod & GoRouter Uygulaması'),
        EventScheduleItem(time: '16:40', title: 'Soru-Cevap ve Kapanış'),
      ],
    ),
    EventModel(
      id: 'evt-siber-ctf',
      title: 'Kampüs İçi Siber Güvenlik & CTF Yarışması',
      category: 'Siber Güvenlik',
      shortDescription:
          'Web güvenliği, kriptografi ve ağ analizi kategorilerinde uygulamalı Capture The Flag heyecanı.',
      description:
          'Etik hackerlık ve uygulama güvenliğine ilgi duyan öğrenciler için hazırlanmış uygulamalı CTF yarışması. JWT güvenliği, OWASP Top 10 senaryoları ve kriptografik bayrak yakalama görevleriyle hem öğrenin hem yarışın.',
      dateLabel: '08 Ocak 2027',
      timeLabel: '13:00 - 17:30',
      location: 'Cengiz Andiç Kültür Merkezi',
      locationDetail: 'Zeve Kampüsü, Cengiz Andiç Kültür Merkezi Salon-B',
      organizer: 'Siber Güvenlik & QA Ekibi',
      speaker: 'Barış Someroğlu',
      registeredCount: 57,
      quota: 60,
      status: EventRegistrationStatus.open,
      isPast: false,
      visualTheme: TechVisualTheme.midnightBlue,
      iconKey: 'security',
      highlights: [
        'OWASP Top 10 ve mobil API güvenliği odaklı gerçekçi CTF soruları',
        'Başlangıç seviyesi için 45 dakikalık ısınma brifingi',
        'İlk 3 sıraya siber güvenlik eğitim bursu',
      ],
      schedule: [
        EventScheduleItem(time: '13:00', title: 'Kayıt QR Doğrulama & Ağ Kurulumu'),
        EventScheduleItem(time: '13:30', title: 'CTF Kuralları ve Başlangıç'),
        EventScheduleItem(time: '16:45', title: 'Çözüm İncelemeleri (Write-up)'),
      ],
    ),
    EventModel(
      id: 'evt-kariyer-soylesi',
      title: 'Yazılım Mühendisliğinde Kariyer & Açık Kaynak',
      category: 'Söyleşi',
      shortDescription:
          'Üniversite yıllarında güçlü teknik portföy oluşturma, açık kaynak katkısı ve staj mülakatlarına hazırlık.',
      description:
          'Mezun mühendisler ve topluluk liderleriyle yazılım sektöründeki güncel beklentileri, teknik mülakat süreçlerini ve ekip içi GitHub iş akışlarını konuşuyoruz.',
      dateLabel: '15 Ocak 2027',
      timeLabel: '15:30 - 17:30',
      location: 'İİBF Konferans Salonu',
      locationDetail: 'Zeve Kampüsü, İktisadi ve İdari Bilimler Fakültesi Ana Salon',
      organizer: 'Kariyer & Girişimcilik Komitesi',
      speaker: 'Konuk Kıdemli Yazılım Mühendisleri',
      registeredCount: 64,
      quota: 120,
      status: EventRegistrationStatus.open,
      isPast: false,
      visualTheme: TechVisualTheme.indigoCyan,
      iconKey: 'career',
      highlights: [
        'CV ve GitHub profilini öne çıkaran pratik ipuçları',
        'Canlı teknik mülakat ve sistem tasarımı değerlendirmesi',
        'Etkinlik sonrası networking ve kahve molası',
      ],
      schedule: [
        EventScheduleItem(time: '15:30', title: 'Panel Açılışı'),
        EventScheduleItem(time: '16:15', title: 'Açık Kaynak & Staj Deneyimleri'),
        EventScheduleItem(time: '17:00', title: 'Öğrenci Soru-Cevap Oturumu'),
      ],
    ),
    EventModel(
      id: 'evt-nestjs-workshop',
      title: 'NestJS, Prisma ve PostgreSQL ile API Tasarımı',
      category: 'Eğitim',
      shortDescription:
          'Web ve mobil istemciler için tek merkezli REST API, JWT yetkilendirme ve Prisma şema modelleme atölyesi.',
      description:
          'YYÜ Teknoloji Topluluğu ortak backend mimarisinde kullanılan NestJS, Prisma ORM ve PostgreSQL teknolojilerini uygulamalı örneklerle incelediğimiz teknik atölye.',
      dateLabel: '04 Aralık 2026',
      timeLabel: '14:00 - 16:30',
      location: 'Mühendislik Fak. D-104',
      locationDetail: 'Zeve Kampüsü, Mühendislik Fakültesi Derslik D-104',
      organizer: 'Backend & Veritabanı Komitesi',
      speaker: 'Medine Akıncı & Serhat Pulat',
      registeredCount: 40,
      quota: 40,
      status: EventRegistrationStatus.attended,
      isPast: true,
      visualTheme: TechVisualTheme.navyElectric,
      iconKey: 'backend',
      qrToken: 'yyu_evt_3b8e5d1a9c4f2076e1a8b5d3f7c294e0',
      registeredAtLabel: '01 Aralık 2026 • 11:15',
      highlights: [
        'DTO doğrulama ve standart hata zarfı tasarımı',
        'PostgreSQL indeksleme ve Prisma migration akışı',
        'RBAC rol bazlı erişim kontrolü',
      ],
      schedule: [
        EventScheduleItem(time: '14:00', title: 'NestJS Modül Yapısı'),
        EventScheduleItem(time: '15:00', title: 'Prisma Şema ve Sorgu Optimizasyonu'),
        EventScheduleItem(time: '16:00', title: 'Swagger Sözleşmesi & Kapanış'),
      ],
    ),
    EventModel(
      id: 'evt-tanisma-bulusmasi',
      title: 'YYÜ Teknoloji Güz Dönemi Tanışma Buluşması',
      category: 'Buluşma',
      shortDescription:
          'Yeni dönem hedefleri, komite tanıtımları ve kampüs teknoloji ekosistemi yol haritası buluşması.',
      description:
          'Güz dönemi başında tüm yeni ve mevcut üyelerimizle bir araya gelerek komitelerimizi, dönem projelerimizi ve etkinlik takvimimizi paylaştık.',
      dateLabel: '12 Kasım 2026',
      timeLabel: '16:00 - 18:00',
      location: 'Zeve Kampüsü Gençlik Ofisi',
      locationDetail: 'Öğrenci Yaşam Merkezi 1. Kat, Gençlik Ofisi',
      organizer: 'Yönetim Kurulu',
      speaker: 'YYÜ Teknoloji Yönetim Ekibi',
      registeredCount: 85,
      quota: 85,
      status: EventRegistrationStatus.attended,
      isPast: true,
      visualTheme: TechVisualTheme.navyTurquoise,
      iconKey: 'community',
      qrToken: 'yyu_evt_7d2a4f9c1e8b3650a4c7d9e2f1b863a5',
      registeredAtLabel: '09 Kasım 2026 • 20:05',
      highlights: [
        'Komite liderleriyle birebir tanışma',
        'Dönem projeleri ve açık görev dağılımı',
        'Topluluk içi iletişim kanallarının tanıtımı',
      ],
      schedule: [
        EventScheduleItem(time: '16:00', title: 'Karşılama & Tanışma'),
        EventScheduleItem(time: '16:40', title: 'Komite Sunumları'),
        EventScheduleItem(time: '17:30', title: 'Ekip Kayıtları ve Fotoğraf'),
      ],
    ),
  ];
}

final eventsProvider = StateNotifierProvider<EventsNotifier, List<EventModel>>((
  ref,
) {
  return EventsNotifier();
});

/// Blog, teknik makale ve topluluk haberleri listesi.
final blogArticlesProvider = Provider<List<BlogArticleModel>>((ref) {
  return const [
    BlogArticleModel(
      slug: 'flutter-feature-first-mimari',
      title: 'Flutter Projelerinde Feature-First Mimari ve Riverpod Rehberi',
      excerpt:
          'Büyüyen mobil ekiplerde kod çakışmalarını azaltan modüler klasör yapısı, tasarım tokenları ve GoRouter kullanımı.',
      category: 'Flutter',
      contentType: 'Makale',
      tags: ['Flutter', 'Riverpod', 'Mimari'],
      authorName: 'Ömer Erdem',
      authorRole: 'Mobil Mimari & Entegrasyon',
      publishedAtLabel: '14 Aralık 2026',
      readMinutes: 6,
      visualTheme: TechVisualTheme.navyTurquoise,
      iconKey: 'flutter',
      markdownContent: '''
## Neden Feature-First Klasör Yapısı?

Birden fazla geliştiricinin aynı Flutter reposunda paralel çalıştığı projelerde, dosyaları yalnızca teknik katmanlara (`screens/`, `widgets/`, `models/`) ayırmak kısa sürede çakışmalara yol açar. **Feature-First** yaklaşımda her iş modülü kendi `data`, `domain` ve `presentation` sınırlarını korur.

### Önerilen Modül Düzeni

```text
lib/
├── core/        # Tema, router, ağ istemcisi ve güvenli depolama
├── shared/      # Ortak modeller ve tasarım sistemi bileşenleri
└── features/
    ├── home/
    ├── events/
    ├── blog/
    ├── notifications/
    └── profile/
```

### Riverpod ile Temiz Durum Yönetimi

- **Tek doğruluk kaynağı:** Etkinlik kayıt durumu güncellendiğinde hem Ana Akış kartı, hem QR Bilet ekranı hem de Profil geçmişi anında senkronize olur.
- **Test edilebilirlik:** `ProviderScope` sayesinde tüm ekranlar gerçek ağ isteği olmadan deterministik mock verilerle doğrulanabilir.

> **İpucu:** Renk ve boşluk değerlerini ekranlara ham olarak yazmak yerine `AppColors` ve `AppSpacing` sabitlerinden okumak, tasarım tutarlılığını kalıcı kılar.
''',
    ),
    BlogArticleModel(
      slug: 'yyu-bahar-komite-basvurulari',
      title: 'YYÜ Teknoloji Topluluğu Bahar Dönemi Komite Başvuruları Açıldı',
      excerpt:
          'Yazılım, Yapay Zeka, Siber Güvenlik, UI/UX Tasarım ve DevOps komitelerimizde yeni dönem ekip arkadaşlarımızı arıyoruz.',
      category: 'Topluluk',
      contentType: 'Haber',
      tags: ['Topluluk', 'Haber', 'Duyuru'],
      authorName: 'Esmanur Yıldız',
      authorRole: 'UI / UX Tasarım Ekibi',
      publishedAtLabel: '15 Aralık 2026',
      readMinutes: 3,
      visualTheme: TechVisualTheme.navyElectric,
      iconKey: 'news',
      markdownContent: '''
## Yeni Dönemde Sen de Aramıza Katıl!

Van Yüzüncü Yıl Üniversitesi Teknoloji Topluluğu olarak 2026-2027 Bahar döneminde gerçek dünya projeleri geliştirmeye devam ediyoruz. Mobil uygulamamız, web platformumuz ve kampüs içi teknik eğitimlerimizde aktif sorumluluk almak isteyen tüm bölümlerden öğrencileri bekliyoruz.

### Açık Komiteler

1. **Yazılım Geliştirme Komitesi:** Flutter, Next.js ve NestJS projeleri.
2. **Yapay Zeka & Veri Bilimi:** LLM ajanları, görüntü işleme ve veri analizi atölyeleri.
3. **Siber Güvenlik & QA:** CTF hazırlıkları, güvenli kod inceleme ve otomasyon testleri.
4. **UI / UX Tasarım:** Figma tasarım sistemi, mobil prototipleme ve erişilebilirlik.

### Başvuru Takvimi

- **Son Başvuru:** 31 Aralık 2026, 23:59
- **Tanışma Görüşmeleri:** 4 - 6 Ocak 2027

Sorularınız için topluluk bildirim merkezini ve etkinlik takvimini takip edebilirsiniz.
''',
    ),
    BlogArticleModel(
      slug: 'mobil-uygulamalarda-jwt-guvenligi',
      title: 'Mobil Uygulamalarda JWT Oturum ve Kriptografik QR Güvenliği',
      excerpt:
          'Access/Refresh token saklama standartları, Keychain/Keystore kullanımı ve tahmin edilemez QR bilet tasarımı.',
      category: 'Siber Güvenlik',
      contentType: 'Makale',
      tags: ['Siber Güvenlik', 'Flutter', 'JWT'],
      authorName: 'Barış Someroğlu',
      authorRole: 'Proje Lideri & Siber Güvenlik',
      publishedAtLabel: '12 Aralık 2026',
      readMinutes: 5,
      visualTheme: TechVisualTheme.midnightBlue,
      iconKey: 'security',
      markdownContent: '''
## Tokenlar Neden Düz Metin Depolanmaz?

Mobil cihazlarda oturum belirteçlerinin (JWT Access ve Refresh Token) `SharedPreferences` gibi şifresiz depolama alanlarında tutulması ciddi bir güvenlik zafiyetidir. Bunun yerine **iOS Keychain** ve **Android Keystore** tabanlı `flutter_secure_storage` kullanılmalıdır.

### QR Bilet ve Dijital Kimlik Kartı İlkeleri

Etkinlik girişlerinde kullanılan QR kodların içine asla sıralı `user_id` veya `event_id` doğrudan yazılmamalıdır:

- **Yanlış Yaklaşım:** `event=12&user=48` (kolayca tahmin edilip taklit edilebilir)
- **Doğru Yaklaşım:** Sunucu tarafından üretilen tekil, kriptografik `qr_token` değeri (örn. 128/256-bit rastgele hex).

### İstemci Tarafı Güvenlik Kontrol Listesi

- Hassas veriler (`password`, `token`, `email`) asla `print()` veya `debugPrint()` ile loglanmamalıdır.
- Sunucudan gelen teknik yığın izleri (stack trace) kullanıcıya gösterilmemeli, sade hata mesajlarına dönüştürülmelidir.
- Blog ve haber içerikleri ham HTML çalıştırılmadan güvenli Markdown katmanında render edilmelidir.
''',
    ),
    BlogArticleModel(
      slug: 'yapay-zeka-ajanlari-2026',
      title: 'Üniversite Projelerinde Yapay Zeka Ajanları ve RAG Mimarisi',
      excerpt:
          'Büyük dil modellerini kampüs veri kaynaklarıyla güvenli biçimde bağlamak için pratik RAG desenleri.',
      category: 'Yapay Zeka',
      contentType: 'Makale',
      tags: ['Yapay Zeka', 'LLM', 'RAG'],
      authorName: 'Deniz Bilici',
      authorRole: 'Mobil & AI Geliştirici',
      publishedAtLabel: '10 Aralık 2026',
      readMinutes: 7,
      visualTheme: TechVisualTheme.indigoCyan,
      iconKey: 'ai',
      markdownContent: '''
## RAG (Retrieval-Augmented Generation) Nedir?

Bir dil modelini sıfırdan eğitmek yerine, güncel belgeleri vektör veritabanında indeksleyip sorgu anında ilgili parçaları bağlama eklemek hem maliyeti düşürür hem de halüsinasyon riskini azaltır.

### Kampüs Kullanım Senaryoları

- **Yönetmelik ve Ders Kataloğu Asistanı:** Öğrencilerin sınav, staj ve ders kayıt yönergelerine kaynaklı yanıt alması.
- **Topluluk Bilgi Tabanı:** Eski atölye notları ve teknik dokümanlarda anlamsal arama.

### Başarılı Bir RAG Pipeline İçin 3 Adım

1. Dokümanları anlam bütünlüğünü koruyan parçalara (`chunk`) bölün.
2. Hibrit arama (anahtar kelime + vektör benzerliği) ile en doğru bağlamı seçin.
3. Yanıtların yanında mutlaka kaynak belge referansını kullanıcıya gösterin.
''',
    ),
    BlogArticleModel(
      slug: 'nestjs-prisma-hizli-baslangic',
      title: 'Ortak Backend Mimarisi: NestJS, Prisma ve PostgreSQL İpuçları',
      excerpt:
          'Web ve mobil uygulamaları tek API üzerinden beslerken yüksek performanslı şema ve sözleşme tasarımı.',
      category: 'Backend',
      contentType: 'Makale',
      tags: ['Backend', 'NestJS', 'PostgreSQL'],
      authorName: 'Medine Akıncı',
      authorRole: 'Backend & API Geliştiricisi',
      publishedAtLabel: '07 Aralık 2026',
      readMinutes: 8,
      visualTheme: TechVisualTheme.navyElectric,
      iconKey: 'backend',
      markdownContent: '''
## Tek Merkezli API ile Web ve Mobil Uyumu

Web sitesi ve Flutter mobil uygulaması aynı topluluk verisini tükettiğinde, ortak bir **REST API Sözleşmesi (Swagger/OpenAPI)** belirlemek ekip hızını katlar.

### Performans ve Tutarlılık Kuralları

- **Sayfalama (Pagination):** Etkinlik ve blog listeleme uçları mutlaka `page` ve `limit` parametreleriyle dönmelidir.
- **İndeksleme:** `events(starts_at)`, `event_registrations(qr_token)` ve `notifications(user_id, is_read)` kolonlarında bileşik indeksler sorgu süresini milisaniyelere indirir.
- **Contract-First Geliştirme:** Mobil ekip mock JSON sözleşmesiyle paralel geliştirme yaparken backend uçları hazır olduğunda tek bir ortam bayrağıyla canlıya geçilebilir.
''',
    ),
    BlogArticleModel(
      slug: 'ilk-staj-ve-github-portfolyosu',
      title: 'Mühendislik Öğrencileri İçin Etkili GitHub Portföyü Hazırlama',
      excerpt:
          'Staj başvurularında fark yaratmak için README kalitesi, anlamlı commit geçmişi ve canlı demo stratejisi.',
      category: 'Kariyer',
      contentType: 'Makale',
      tags: ['Kariyer', 'Açık Kaynak', 'Git'],
      authorName: 'Ahmet Can Doğmaz',
      authorRole: 'Mobil Geliştirici',
      publishedAtLabel: '03 Aralık 2026',
      readMinutes: 4,
      visualTheme: TechVisualTheme.navyTurquoise,
      iconKey: 'career',
      markdownContent: '''
## Kodunuz Kadar Sunumunuz da Önemlidir

Teknik değerlendirmelerde inceleyen kişi projenizin kaynak koduna bakmadan önce ilk 30 saniyede `README.md` dosyanızı tarar.

### Güçlü Bir Repo Kontrol Listesi

- **Net Proje Özeti:** Uygulama hangi problemi çözüyor ve hangi mimari kararlar alındı?
- **Ekran Görüntüleri / GIF:** Mobil uygulamanın temel akışlarını görsel olarak paylaşın.
- **Temiz Branch & PR Disiplini:** Doğrudan `main` üzerine push yapmak yerine `feat/` dalları ve açıklayıcı Pull Request'ler kullanın.
- **Otomatik Analiz ve Test:** `flutter analyze` ve temel widget testlerinin yeşil geçmesi profesyonellik göstergesidir.
''',
    ),
  ];
});

/// Kullanıcının kaydettiği (bookmark) makale slug listesi.
class BookmarkedArticlesNotifier extends StateNotifier<Set<String>> {
  BookmarkedArticlesNotifier()
    : super({'flutter-feature-first-mimari', 'mobil-uygulamalarda-jwt-guvenligi'});

  void toggle(String slug) {
    if (state.contains(slug)) {
      state = {...state}..remove(slug);
    } else {
      state = {...state, slug};
    }
  }
}

final bookmarkedArticlesProvider =
    StateNotifierProvider<BookmarkedArticlesNotifier, Set<String>>((ref) {
      return BookmarkedArticlesNotifier();
    });

/// Bildirim Merkezi durum yöneticisi (okundu/okunmadı, tümünü okundu işaretle, yeni bildirim ekle).
class NotificationsNotifier extends StateNotifier<List<AppNotificationModel>> {
  NotificationsNotifier() : super(_initialNotifications);

  void markAsRead(String id) {
    state = [
      for (final item in state)
        if (item.id == id) item.copyWith(isRead: true) else item,
    ];
  }

  void toggleRead(String id) {
    state = [
      for (final item in state)
        if (item.id == id) item.copyWith(isRead: !item.isRead) else item,
    ];
  }

  void markAllAsRead() {
    state = [for (final item in state) item.copyWith(isRead: true)];
  }

  void addRegistrationNotification(EventModel event) {
    final newNotification = AppNotificationModel(
      id: 'notif-${DateTime.now().millisecondsSinceEpoch}',
      title: 'Kaydın Onaylandı: ${event.title}',
      body:
          '${event.dateLabel} • ${event.timeLabel} için kriptografik QR biletin oluşturuldu. Girişte bilet ekranını gösterebilirsin.',
      timeAgo: 'Şimdi',
      category: NotificationCategory.event,
      isRead: false,
      targetRoute: '/events/${event.id}/qr-ticket',
      actionLabel: 'QR Bileti Aç',
    );
    state = [newNotification, ...state];
  }

  static const List<AppNotificationModel> _initialNotifications = [
    AppNotificationModel(
      id: 'notif-1',
      title: 'QR Biletin Hazır: Van YYÜ Hackathon 2026',
      body:
          '26 Aralık 09:30’da Mühendislik Fak. İnovasyon Merkezi’nde giriş yaparken kriptografik QR biletini okutmayı unutma.',
      timeAgo: '15 dk önce',
      category: NotificationCategory.event,
      isRead: false,
      targetRoute: '/events/evt-hackathon-2026/qr-ticket',
      actionLabel: 'QR Bileti Gör',
    ),
    AppNotificationModel(
      id: 'notif-2',
      title: 'Son 3 Kontenjan: Siber Güvenlik & CTF',
      body:
          'Kampüs içi CTF yarışmasında kontenjan dolmak üzere. Tek tıkla yerini ayırtabilirsin.',
      timeAgo: '2 saat önce',
      category: NotificationCategory.announcement,
      isRead: false,
      targetRoute: '/events/evt-siber-ctf',
      actionLabel: 'Etkinliğe Git',
    ),
    AppNotificationModel(
      id: 'notif-3',
      title: 'Yeni Makale: Mobil Uygulamalarda JWT Güvenliği',
      body:
          'Siber Güvenlik ekibinden Barış Someroğlu, Secure Storage ve QR bilet güvenliğini kaleme aldı.',
      timeAgo: '5 saat önce',
      category: NotificationCategory.article,
      isRead: false,
      targetRoute: '/blog/mobil-uygulamalarda-jwt-guvenligi',
      actionLabel: 'Makaleyi Oku',
    ),
    AppNotificationModel(
      id: 'notif-4',
      title: 'Katılımın Onaylandı: NestJS & Prisma Atölyesi',
      body:
          '04 Aralık tarihli teknik atölye katılımın kapıda QR ile doğrulandı ve profil geçmişine eklendi.',
      timeAgo: '11 gün önce',
      category: NotificationCategory.event,
      isRead: true,
      targetRoute: '/events/evt-nestjs-workshop/qr-ticket',
      actionLabel: 'Bilet Kaydını Gör',
    ),
    AppNotificationModel(
      id: 'notif-5',
      title: 'Bahar Dönemi Komite Başvuruları Başladı',
      body:
          'Yazılım, Yapay Zeka, Siber Güvenlik ve Tasarım komiteleri için başvuru detaylarını incele.',
      timeAgo: '1 gün önce',
      category: NotificationCategory.announcement,
      isRead: true,
      targetRoute: '/blog/yyu-bahar-komite-basvurulari',
      actionLabel: 'Haberi Oku',
    ),
    AppNotificationModel(
      id: 'notif-6',
      title: 'Dijital QR Üye Kimlik Kartın Aktif',
      body:
          '2026-2027 dönemi YYÜ Teknoloji Topluluğu dijital kimlik kartın profil sekmesinde hazır.',
      timeAgo: '2 hafta önce',
      category: NotificationCategory.system,
      isRead: true,
      targetRoute: '/profile/qr-card',
      actionLabel: 'Kimlik Kartını Aç',
    ),
  ];
}

final notificationsProvider =
    StateNotifierProvider<NotificationsNotifier, List<AppNotificationModel>>((
      ref,
    ) {
      return NotificationsNotifier();
    });

final unreadNotificationCountProvider = Provider<int>((ref) {
  final notifications = ref.watch(notificationsProvider);
  return notifications.where((n) => !n.isRead).length;
});
