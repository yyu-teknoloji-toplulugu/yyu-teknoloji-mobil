// ============================================================================
// DOSYA: lib/features/home/presentation/screens/home_screen.dart
// GÖREV: Issue #9 — Ana Akış Ekranı (Yaklaşan Etkinlikler ve Duyurular)
// ============================================================================

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/router/route_names.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/models/announcement_dto.dart';
import '../../../../shared/models/event_dto.dart';
import '../../../../shared/widgets/empty_view.dart';
import '../../../../shared/widgets/error_view.dart';
import '../../../../shared/widgets/loading_view.dart';
import '../providers/home_controller.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  static const Color _navy950 = Color(0xFF071426);
  static const Color _navy900 = Color(0xFF0B1F3A);
  static const Color _navy800 = Color(0xFF132E54);
  static const Color _electric600 = Color(0xFF1D5EFF);
  static const Color _electric100 = Color(0xFFE8F0FF);
  static const Color _turquoise400 = Color(0xFF22D3E6);
  static const Color _gray50 = Color(0xFFF6F8FB);
  static const Color _gray200 = Color(0xFFDCE3EE);
  static const Color _gray600 = Color(0xFF4E5D75);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final homeAsync = ref.watch(homeControllerProvider);

    return Scaffold(
      backgroundColor: _gray50,
      appBar: AppBar(
        title: const Text('Ana Akış'),
        actions: [
          homeAsync.maybeWhen(
            data: (feed) => _NotificationBellButton(
              unreadCount: feed.unreadNotifications,
              onPressed: () => context.push(RouteNames.notifications),
            ),
            orElse: () => _NotificationBellButton(
              unreadCount: 0,
              onPressed: () => context.push(RouteNames.notifications),
            ),
          ),
        ],
      ),
      body: homeAsync.when(
        loading: () => const LoadingView(message: 'Ana akış yükleniyor...'),
        error: (error, _) => ErrorView(
          message: error.toString(),
          onRetry: () => ref.read(homeControllerProvider.notifier).refresh(),
        ),
        data: (feed) => RefreshIndicator(
          onRefresh: () => ref.read(homeControllerProvider.notifier).refresh(),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
            children: [
              // 1. Vurgulu Öne Çıkan Duyuru Kartı
              _HeroAnnouncementCard(
                announcement: feed.announcements.isNotEmpty
                    ? feed.announcements.first
                    : null,
                onExploreEvents: () => context.go(RouteNames.events),
              ),
              const SizedBox(height: 24),

              // 2. Yaklaşan Etkinlikler Başlığı + Tümünü Gör
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Yaklaşan Etkinlikler',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: _navy900,
                      ),
                    ),
                  ),
                  TextButton(
                    key: const Key('home_see_all_events'),
                    onPressed: () => context.go(RouteNames.events),
                    child: const Text('Tümünü Gör'),
                  ),
                ],
              ),
              const SizedBox(height: 8),

              if (feed.upcomingEvents.isEmpty)
                const EmptyView(
                  message: 'Yaklaşan etkinlik bulunmuyor.',
                  icon: Icons.event_busy_outlined,
                )
              else
                for (final event in feed.upcomingEvents) ...[
                  _HomeEventSummaryCard(
                    event: event,
                    onTap: () => context.push('/events/${event.id}'),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                ],

              // 3. Topluluk Duyuruları
              if (feed.announcements.isNotEmpty) ...[
                const SizedBox(height: 20),
                const Text(
                  'Topluluk Duyuruları',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: _navy900,
                  ),
                ),
                const SizedBox(height: 12),
                for (final item in feed.announcements) ...[
                  _AnnouncementTile(announcement: item),
                  const SizedBox(height: AppSpacing.sm),
                ],
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _NotificationBellButton extends StatelessWidget {
  const _NotificationBellButton({
    required this.unreadCount,
    required this.onPressed,
  });

  final int unreadCount;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          IconButton(
            key: const Key('home_notifications_button'),
            tooltip: 'Bildirimler',
            icon: const Icon(Icons.notifications_outlined),
            onPressed: onPressed,
          ),
          if (unreadCount > 0)
            Positioned(
              right: 6,
              top: 6,
              child: IgnorePointer(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 5,
                    vertical: 1,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFDC2626),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    unreadCount > 9 ? '9+' : '$unreadCount',
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _HeroAnnouncementCard extends StatelessWidget {
  const _HeroAnnouncementCard({
    required this.announcement,
    required this.onExploreEvents,
  });

  final AnnouncementDto? announcement;
  final VoidCallback onExploreEvents;

  @override
  Widget build(BuildContext context) {
    final title = announcement?.title ?? 'YYÜ Teknoloji Topluluğu';
    final content =
        announcement?.content ??
        'Kampüsteki yazılım atölyeleri, hackathonlar ve teknik buluşmalar için hemen yerini ayırt.';

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            HomeScreen._navy950,
            HomeScreen._navy900,
            HomeScreen._navy800,
          ],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: HomeScreen._turquoise400.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(999),
            ),
            child: const Text(
              'ÖNE ÇIKAN DUYURU',
              style: TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w700,
                letterSpacing: 0.8,
                color: HomeScreen._turquoise400,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            title,
            style: const TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.w800,
              color: Colors.white,
              height: 1.25,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            content,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 13.5,
              color: Color(0xFFC2CDDD),
              height: 1.45,
            ),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: onExploreEvents,
            style: FilledButton.styleFrom(
              backgroundColor: HomeScreen._electric600,
              foregroundColor: Colors.white,
            ),
            icon: const Icon(Icons.explore_outlined, size: 18),
            label: const Text('Etkinlikleri Keşfet'),
          ),
        ],
      ),
    );
  }
}

class _HomeEventSummaryCard extends StatelessWidget {
  const _HomeEventSummaryCard({required this.event, required this.onTap});

  final EventDto event;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(AppSpacing.radiusLg);
    final dateText = _formatDate(event.startsAt);
    final regCount = event.count?.registrations ?? 0;
    final capacityText = event.capacity != null
        ? '$regCount/${event.capacity} katılımcı'
        : '$regCount katılımcı';

    return Material(
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: const BorderSide(color: HomeScreen._gray200),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  if (event.committee != null)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: HomeScreen._electric100,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        event.committee!.name,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: HomeScreen._electric600,
                        ),
                      ),
                    ),
                  const Spacer(),
                  Text(
                    dateText,
                    style: const TextStyle(
                      fontSize: 12,
                      color: HomeScreen._gray600,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                event.title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: HomeScreen._navy900,
                ),
              ),
              if (event.summary != null && event.summary!.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(
                  event.summary!,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13.5,
                    color: HomeScreen._gray600,
                  ),
                ),
              ],
              const SizedBox(height: 10),
              Row(
                children: [
                  const Icon(
                    Icons.location_on_outlined,
                    size: 16,
                    color: HomeScreen._gray600,
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      event.location ?? 'YYÜ Kampüs',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: HomeScreen._gray600,
                      ),
                    ),
                  ),
                  Text(
                    capacityText,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: HomeScreen._electric600,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatDate(DateTime? dt) {
    if (dt == null) return 'Yakında';
    final local = dt.toLocal();
    final day = local.day.toString().padLeft(2, '0');
    final month = local.month.toString().padLeft(2, '0');
    final hour = local.hour.toString().padLeft(2, '0');
    final minute = local.minute.toString().padLeft(2, '0');
    return '$day.$month.${local.year} • $hour:$minute';
  }
}

class _AnnouncementTile extends StatelessWidget {
  const _AnnouncementTile({required this.announcement});

  final AnnouncementDto announcement;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(color: HomeScreen._gray200),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: announcement.isPinned
                  ? HomeScreen._electric100
                  : HomeScreen._gray50,
              borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
            ),
            child: Icon(
              announcement.isPinned
                  ? Icons.push_pin_outlined
                  : Icons.campaign_outlined,
              size: 20,
              color: HomeScreen._electric600,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  announcement.title,
                  style: const TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                    color: HomeScreen._navy900,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  announcement.content,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13,
                    color: HomeScreen._gray600,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
