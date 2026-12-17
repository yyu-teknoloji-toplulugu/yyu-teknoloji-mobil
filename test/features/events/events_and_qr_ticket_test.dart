import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yyu_teknoloji_mobil/features/events/domain/events_repository.dart';
import 'package:yyu_teknoloji_mobil/features/events/presentation/screens/event_qr_ticket_screen.dart';
import 'package:yyu_teknoloji_mobil/features/profile/presentation/widgets/qr_code_view.dart';
import 'package:yyu_teknoloji_mobil/features/home/domain/home_feed.dart';
import 'package:yyu_teknoloji_mobil/features/home/presentation/providers/home_controller.dart';
import 'package:yyu_teknoloji_mobil/features/home/presentation/screens/home_screen.dart';
import 'package:yyu_teknoloji_mobil/shared/models/announcement_dto.dart';
import 'package:yyu_teknoloji_mobil/shared/models/blog_post_dto.dart';
import 'package:yyu_teknoloji_mobil/shared/models/event_dto.dart';
import 'package:yyu_teknoloji_mobil/shared/models/event_registration_dto.dart';

void main() {
  group('EventRegistrationStatus', () {
    test('API durumlarını Türkçe etiketlere eşler', () {
      expect(
        EventRegistrationStatus.fromApi('REGISTERED'),
        EventRegistrationStatus.registered,
      );
      expect(EventRegistrationStatus.registered.label, 'Kayıtlı');

      expect(
        EventRegistrationStatus.fromApi('ATTENDED'),
        EventRegistrationStatus.attended,
      );
      expect(EventRegistrationStatus.attended.label, 'Katıldı');

      expect(
        EventRegistrationStatus.fromApi('CANCELLED'),
        EventRegistrationStatus.cancelled,
      );
      expect(EventRegistrationStatus.cancelled.label, 'İptal');
    });
  });

  group('EventQrTicketScreen', () {
    testWidgets('etkinlik başlığını, rozeti ve QR bileti gösterir', (
      tester,
    ) async {
      const registration = EventRegistrationDto(
        id: 'reg_1',
        eventId: 'evt_1',
        qrToken: '0123456789abcdef0123456789abcdef0123456789abcdef',
        status: 'REGISTERED',
        event: EventDto(
          id: 'evt_1',
          title: 'Flutter Atölyesi',
          slug: 'flutter-atolyesi',
          location: 'Mühendislik B101',
          status: 'UPCOMING',
        ),
      );

      await tester.pumpWidget(
        const MaterialApp(
          home: EventQrTicketScreen(registration: registration),
        ),
      );

      expect(find.text('Flutter Atölyesi'), findsOneWidget);
      expect(find.text('Kayıtlı'), findsOneWidget);
      expect(find.text('Mühendislik B101'), findsOneWidget);
      expect(find.byType(SecureQrCodeView), findsOneWidget);
    });
  });

  group('HomeScreen', () {
    testWidgets('yaklaşan etkinlikler, duyurular ve blog özetini gösterir', (
      tester,
    ) async {
      const feed = HomeFeed(
        upcomingEvents: [
          EventDto(
            id: 'evt_1',
            title: 'Dart & Riverpod Semineri',
            slug: 'dart-riverpod',
            location: 'Konferans Salonu',
            status: 'UPCOMING',
          ),
        ],
        announcements: [
          AnnouncementDto(
            id: 'ann_1',
            title: 'Bahar Dönemi Başvuruları',
            slug: 'bahar-basvuru',
            content: 'Yeni dönem komite başvuruları açıldı.',
            isPinned: true,
          ),
        ],
        featuredPosts: [
          BlogPostDto(
            id: 'post_1',
            title: 'Clean Architecture Nedir?',
            slug: 'clean-architecture',
            readingTimeMinutes: 4,
          ),
        ],
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            homeFeedProvider.overrideWith((ref) async => feed),
          ],
          child: const MaterialApp(home: HomeScreen()),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Yaklaşan Etkinlikler'), findsOneWidget);
      expect(find.text('Dart & Riverpod Semineri'), findsOneWidget);
      expect(find.text('Son Duyurular & Haberler'), findsOneWidget);
      expect(find.text('Bahar Dönemi Başvuruları'), findsOneWidget);
      expect(find.text('Öne Çıkan Blog Yazıları'), findsOneWidget);
      expect(find.text('Clean Architecture Nedir?'), findsOneWidget);
    });
  });
}
