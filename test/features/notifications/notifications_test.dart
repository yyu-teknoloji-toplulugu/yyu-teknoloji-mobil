import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yyu_teknoloji_mobil/core/router/route_names.dart';
import 'package:yyu_teknoloji_mobil/features/notifications/data/notifications_repository_impl.dart';
import 'package:yyu_teknoloji_mobil/features/notifications/domain/notification_deep_link.dart';
import 'package:yyu_teknoloji_mobil/features/notifications/domain/notifications_repository.dart';
import 'package:yyu_teknoloji_mobil/features/notifications/presentation/screens/notifications_screen.dart';
import 'package:yyu_teknoloji_mobil/shared/models/app_notification_dto.dart';

class _FakeNotificationsRepository implements NotificationsRepository {
  _FakeNotificationsRepository(this._items);

  final List<AppNotificationDto> _items;
  final List<String> markedReadIds = [];

  @override
  Future<List<AppNotificationDto>> getNotifications() async => _items;

  @override
  Future<void> markAsRead(String notificationId) async {
    markedReadIds.add(notificationId);
  }

  @override
  Future<void> registerDeviceToken({
    required String token,
    required String platform,
  }) async {}

  @override
  Future<void> deactivateDeviceToken({required String token}) async {}
}

void main() {
  group('Notification Deep-Link', () {
    test('bildirim türüne göre doğru GoRouter rotasını çözer', () {
      expect(
        resolveNotificationRoute(type: AppNotificationType.event, targetId: '1'),
        RouteNames.events,
      );
      expect(
        resolveNotificationRoute(type: AppNotificationType.blog, targetId: '2'),
        RouteNames.blog,
      );
      expect(
        resolveNotificationRoute(type: AppNotificationType.news),
        RouteNames.blog,
      );
      expect(
        resolveNotificationRoute(type: AppNotificationType.application),
        RouteNames.profile,
      );
      expect(
        resolveFcmDataRoute({'type': 'EVENT', 'targetId': 'evt_1'}),
        RouteNames.events,
      );
    });
  });

  group('NotificationsScreen', () {
    testWidgets('bildirimleri listeler, okundu işaretler ve yönlendirir', (
      tester,
    ) async {
      final repo = _FakeNotificationsRepository([
        const AppNotificationDto(
          id: 'notif_1',
          title: 'Yeni Etkinlik',
          body: 'Flutter atölyesi başladı.',
          type: AppNotificationType.event,
          targetId: 'evt_1',
          isRead: false,
        ),
        const AppNotificationDto(
          id: 'notif_2',
          title: 'Yeni Makale',
          body: 'Dart 3 yazısı yayında.',
          type: AppNotificationType.blog,
          targetId: 'post_1',
          isRead: true,
        ),
      ]);

      final router = GoRouter(
        initialLocation: RouteNames.notifications,
        routes: [
          GoRoute(
            path: RouteNames.notifications,
            builder: (_, _) => const NotificationsScreen(),
          ),
          GoRoute(
            path: RouteNames.events,
            builder: (_, _) => const Scaffold(body: Text('Etkinlik Hedefi')),
          ),
        ],
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            notificationsRepositoryProvider.overrideWithValue(repo),
          ],
          child: MaterialApp.router(routerConfig: router),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Bildirimler'), findsOneWidget);
      expect(find.text('Yeni Etkinlik'), findsOneWidget);
      expect(find.text('Yeni Makale'), findsOneWidget);

      await tester.tap(find.text('Yeni Etkinlik'));
      await tester.pumpAndSettle();

      expect(repo.markedReadIds, ['notif_1']);
      expect(find.text('Etkinlik Hedefi'), findsOneWidget);
    });
  });
}
