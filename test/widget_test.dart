import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yyu_teknoloji_mobil/app.dart';
import 'package:yyu_teknoloji_mobil/core/session/session_notifier.dart';
import 'package:yyu_teknoloji_mobil/features/events/data/events_repository.dart';
import 'package:yyu_teknoloji_mobil/features/events/domain/event_models.dart';
import 'package:yyu_teknoloji_mobil/features/home/data/home_repository.dart';
import 'package:yyu_teknoloji_mobil/shared/models/event_dto.dart';
import 'package:yyu_teknoloji_mobil/shared/models/event_registration_dto.dart';

class _AuthenticatedSessionNotifier extends SessionNotifier {
  @override
  SessionStatus build() => SessionStatus.authenticated;
}

class _TestHomeRepository implements HomeRepository {
  @override
  Future<HomeFeedData> fetchHomeFeed() async {
    return const HomeFeedData(
      announcements: [],
      upcomingEvents: [],
      unreadNotifications: 1,
    );
  }
}

class _TestEventsRepository implements EventsRepository {
  @override
  Future<List<EventWithRegistration>> fetchEvents() async => const [];

  @override
  Future<EventDto> fetchEventDetail(String eventId) =>
      throw UnimplementedError();

  @override
  Future<EventRegistrationDto> registerForEvent(String eventId) =>
      throw UnimplementedError();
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

  testWidgets('Uygulama başlangıcı ve 4 sekmeli alt navigasyon çalışır',
      (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sessionProvider.overrideWith(_AuthenticatedSessionNotifier.new),
          homeRepositoryProvider.overrideWithValue(_TestHomeRepository()),
          eventsRepositoryProvider.overrideWithValue(_TestEventsRepository()),
        ],
        child: const YyuTeknolojiApp(),
      ),
    );
    await tester.pumpAndSettle();

    // Başlangıç sekmesi: Ana Akış
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('Ana Akış'), findsAtLeastNWidgets(1));

    // Etkinlikler sekmesine geçiş
    await tester.tap(find.text('Etkinlikler'));
    await tester.pumpAndSettle();
    expect(find.text('Etkinlikler'), findsAtLeastNWidgets(1));

    // Blog/Haberler sekmesine geçiş
    await tester.tap(find.text('Blog/Haberler'));
    await tester.pumpAndSettle();
    expect(find.text('Blog/Haberler'), findsAtLeastNWidgets(1));

    // Profil sekmesine geçiş
    await tester.tap(find.text('Profil'));
    await tester.pumpAndSettle();
    expect(find.text('Profil'), findsAtLeastNWidgets(1));
  });

  testWidgets('Ana Akış üzerinden Bildirimler routeuna gidilebilir',
      (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          sessionProvider.overrideWith(_AuthenticatedSessionNotifier.new),
          homeRepositoryProvider.overrideWithValue(_TestHomeRepository()),
          eventsRepositoryProvider.overrideWithValue(_TestEventsRepository()),
        ],
        child: const YyuTeknolojiApp(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.notifications_outlined));
    await tester.pumpAndSettle();

    expect(find.text('Bildirimler'), findsAtLeastNWidgets(1));
  });
}
