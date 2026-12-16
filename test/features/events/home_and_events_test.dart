// ============================================================================
// DOSYA: test/features/events/home_and_events_test.dart
// GÖREV: Issue #9 — Ana Akış, Etkinlikler, Tek Tıkla Kayıt ve QR Bilet Testleri
// ============================================================================

import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yyu_teknoloji_mobil/core/router/route_names.dart';
import 'package:yyu_teknoloji_mobil/features/events/data/events_repository.dart';
import 'package:yyu_teknoloji_mobil/features/events/domain/event_models.dart';
import 'package:yyu_teknoloji_mobil/features/events/presentation/screens/event_detail_screen.dart';
import 'package:yyu_teknoloji_mobil/features/events/presentation/screens/event_qr_ticket_screen.dart';
import 'package:yyu_teknoloji_mobil/features/events/presentation/screens/events_screen.dart';
import 'package:yyu_teknoloji_mobil/features/home/data/home_repository.dart';
import 'package:yyu_teknoloji_mobil/features/home/presentation/screens/home_screen.dart';
import 'package:yyu_teknoloji_mobil/shared/models/announcement_dto.dart';
import 'package:yyu_teknoloji_mobil/shared/models/event_dto.dart';
import 'package:yyu_teknoloji_mobil/shared/models/event_registration_dto.dart';

class _FakeHomeRepository implements HomeRepository {
  @override
  Future<HomeFeedData> fetchHomeFeed() async {
    return const HomeFeedData(
      announcements: [
        AnnouncementDto(
          id: 'ann_1',
          title: 'Yeni Dönem Kayıtları Başladı',
          slug: 'yeni-donem',
          content: 'Topluluk etkinlik takvimi yayınlandı.',
          isPinned: true,
        ),
      ],
      upcomingEvents: [
        EventDto(
          id: 'evt_1',
          title: 'Flutter Atölyesi',
          slug: 'flutter-atolyesi',
          summary: 'Riverpod ve GoRouter eğitimi',
          location: 'Mühendislik B101',
          status: 'PUBLISHED',
        ),
      ],
      unreadNotifications: 2,
    );
  }
}

class _FakeEventsRepository implements EventsRepository {
  _FakeEventsRepository({this.initialToken});

  final String? initialToken;
  final Map<String, EventRegistrationDto> _regs = {};

  static const _events = [
    EventDto(
      id: 'evt_1',
      title: 'Flutter Atölyesi',
      slug: 'flutter-atolyesi',
      summary: 'Riverpod ve GoRouter eğitimi',
      description: 'Kapsamlı mobil geliştirme eğitimi.',
      location: 'Mühendislik B101',
      capacity: 60,
      status: 'PUBLISHED',
    ),
  ];

  @override
  Future<List<EventWithRegistration>> fetchEvents() async {
    if (initialToken != null && !_regs.containsKey('evt_1')) {
      _regs['evt_1'] = EventRegistrationDto(
        id: 'reg_init',
        eventId: 'evt_1',
        qrToken: initialToken!,
        status: 'REGISTERED',
      );
    }
    return _events
        .map((e) => EventWithRegistration(event: e, registration: _regs[e.id]))
        .toList(growable: false);
  }

  @override
  Future<EventDto> fetchEventDetail(String eventId) async => _events.first;

  @override
  Future<EventRegistrationDto> registerForEvent(String eventId) async {
    final created = EventRegistrationDto(
      id: 'reg_new',
      eventId: eventId,
      qrToken: 'YYU-EVT:a1b2c3d4e5f6a1b2c3d4e5f6a1b2c3d4',
      status: 'REGISTERED',
    );
    _regs[eventId] = created;
    return created;
  }
}

Widget _buildTestApp({
  required String initialLocation,
  required _FakeEventsRepository eventsRepo,
}) {
  final router = GoRouter(
    initialLocation: initialLocation,
    routes: [
      GoRoute(
        path: RouteNames.home,
        builder: (context, state) => const HomeScreen(),
      ),
      GoRoute(
        path: RouteNames.events,
        builder: (context, state) => const EventsScreen(),
      ),
      GoRoute(
        path: '/events/:id',
        builder: (context, state) =>
            EventDetailScreen(eventId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/events/:id/qr-ticket',
        builder: (context, state) =>
            EventQrTicketScreen(eventId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: RouteNames.notifications,
        builder: (context, state) =>
            const Scaffold(body: Center(child: Text('NOTIFICATIONS_PAGE'))),
      ),
    ],
  );

  return ProviderScope(
    overrides: [
      homeRepositoryProvider.overrideWithValue(_FakeHomeRepository()),
      eventsRepositoryProvider.overrideWithValue(eventsRepo),
    ],
    child: MaterialApp.router(routerConfig: router),
  );
}

void main() {
  setUpAll(() {
    dotenv.loadFromString(
      envString: '''
APP_ENV=development
API_BASE_URL=http://10.0.2.2:3001/api/v1
ENABLE_MOCK_API=true
API_TIMEOUT_MS=15000
''',
    );
  });

  testWidgets(
    'HomeScreen duyuru ve etkinlikleri gösterir, bildirimlere gider',
    (tester) async {
      await tester.pumpWidget(
        _buildTestApp(
          initialLocation: RouteNames.home,
          eventsRepo: _FakeEventsRepository(),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.text('Yeni Dönem Kayıtları Başladı'),
        findsAtLeastNWidgets(1),
      );
      expect(find.text('Flutter Atölyesi'), findsOneWidget);

      await tester.tap(find.byKey(const Key('home_notifications_button')));
      await tester.pumpAndSettle();

      expect(find.text('NOTIFICATIONS_PAGE'), findsOneWidget);
    },
  );

  testWidgets(
    'EventsScreen -> Detay -> Tek Tıkla Kayıt -> QR Bilet akışı çalışır',
    (tester) async {
      await tester.pumpWidget(
        _buildTestApp(
          initialLocation: RouteNames.events,
          eventsRepo: _FakeEventsRepository(),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Flutter Atölyesi'), findsOneWidget);

      // Detaya git
      await tester.tap(find.byKey(const Key('event_card_evt_1')));
      await tester.pumpAndSettle();
      expect(find.text('Etkinlik Detayı'), findsOneWidget);

      // Tek tıkla kayıt ol -> otomatik QR bilet ekranına geçer
      await tester.tap(find.byKey(const Key('event_register_button')));
      await tester.pumpAndSettle();

      expect(find.text('Etkinlik QR Biletim'), findsOneWidget);
      expect(find.byKey(const Key('event_qr_ticket_box')), findsOneWidget);
      expect(find.text('YYU-••••-C3D4'), findsOneWidget);
    },
  );

  testWidgets(
    'QR biletinde güvensiz sıralı ID verilirse güvenlik uyarısı verir',
    (tester) async {
      await tester.pumpWidget(
        _buildTestApp(
          initialLocation: '/events/evt_1/qr-ticket',
          eventsRepo: _FakeEventsRepository(initialToken: '12345'),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Geçersiz QR Anahtarı'), findsOneWidget);
    },
  );
}
