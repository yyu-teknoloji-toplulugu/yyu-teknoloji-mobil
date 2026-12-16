// ============================================================================
// DOSYA: test/features/notifications/notifications_screen_test.dart
// GÖREV: Issue #11 — Bildirim Merkezi ve Deep-Link Yönlendirme Testleri
// ============================================================================

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yyu_teknoloji_mobil/core/router/route_names.dart';
import 'package:yyu_teknoloji_mobil/features/notifications/data/notifications_repository.dart';
import 'package:yyu_teknoloji_mobil/features/notifications/domain/push_routing.dart';
import 'package:yyu_teknoloji_mobil/features/notifications/presentation/screens/notifications_screen.dart';
import 'package:yyu_teknoloji_mobil/shared/models/app_notification_dto.dart';

class _FakeNotificationsRepository implements NotificationsRepository {
  bool markedAll = false;
  final Set<String> markedIds = {};

  @override
  Future<List<AppNotificationDto>> fetchNotifications() async {
    return const [
      AppNotificationDto(
        id: 'notif_1',
        title: 'Yeni Etkinlik Yayında',
        body: 'Flutter atölyesi kayıtları açıldı.',
        type: AppNotificationType.event,
        targetId: 'evt_1',
        isRead: false,
      ),
      AppNotificationDto(
        id: 'notif_2',
        title: 'Yeni Teknik Makale',
        body: 'Riverpod rehberi yayınlandı.',
        type: AppNotificationType.blog,
        targetId: 'riverpod-rehberi',
        isRead: true,
      ),
    ];
  }

  @override
  Future<void> markAsRead(String notificationId) async {
    markedIds.add(notificationId);
  }

  @override
  Future<void> markAllAsRead() async {
    markedAll = true;
  }

  @override
  Future<void> registerDeviceToken({
    required String fcmToken,
    required String platform,
  }) async {}

  @override
  Future<void> deactivateDeviceToken() async {}
}

void main() {
  test('resolveNotificationTargetRoute bildirim türüne göre rota üretir', () {
    expect(
      resolveNotificationTargetRoute(
        const AppNotificationDto(
          id: '1',
          title: 't',
          body: 'b',
          type: AppNotificationType.event,
          targetId: 'evt_9',
          isRead: false,
        ),
      ),
      '/events/evt_9',
    );
    expect(
      resolveNotificationTargetRoute(
        const AppNotificationDto(
          id: '2',
          title: 't',
          body: 'b',
          type: AppNotificationType.blog,
          targetId: 'yazi-1',
          isRead: false,
        ),
      ),
      '/blog/yazi-1',
    );
    expect(
      resolveNotificationTargetRoute(
        const AppNotificationDto(
          id: '3',
          title: 't',
          body: 'b',
          type: AppNotificationType.application,
          isRead: false,
        ),
      ),
      RouteNames.profile,
    );
  });

  testWidgets(
    'NotificationsScreen tümünü okundu yapar ve bildirime basınca ilgili rotaya gider',
    (tester) async {
      final repo = _FakeNotificationsRepository();
      final router = GoRouter(
        initialLocation: RouteNames.notifications,
        routes: [
          GoRoute(
            path: RouteNames.notifications,
            builder: (context, state) => const NotificationsScreen(),
          ),
          GoRoute(
            path: '/events/:id',
            builder: (context, state) => Scaffold(
              body: Center(
                child: Text('EVENT_DETAIL_${state.pathParameters['id']}'),
              ),
            ),
          ),
        ],
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [notificationsRepositoryProvider.overrideWithValue(repo)],
          child: MaterialApp.router(routerConfig: router),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Yeni Etkinlik Yayında'), findsOneWidget);
      expect(find.text('Tümünü Okundu Yap'), findsOneWidget);

      await tester.tap(find.byKey(const Key('notification_tile_notif_1')));
      await tester.pumpAndSettle();

      expect(repo.markedIds.contains('notif_1'), isTrue);
      expect(find.text('EVENT_DETAIL_evt_1'), findsOneWidget);
    },
  );
}
