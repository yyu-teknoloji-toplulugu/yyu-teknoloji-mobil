import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/data/icon_helper.dart';
import '../../../../shared/data/mock_app_state.dart';
import '../../../../shared/models/app_models.dart';
import '../../../../shared/widgets/app_status_badge.dart';
import '../../../../shared/widgets/brand_wordmark.dart';
import '../../../../shared/widgets/notification_icon_button.dart';
import '../../../events/presentation/widgets/event_card.dart';
import '../widgets/featured_announcement_slider.dart';

/// Modül 1: Ana Akış ekranı (öne çıkan duyuru sliderı, aktif QR hızlı erişimi, yaklaşan etkinlikler & öne çıkan içerikler).
class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final announcements = ref.watch(featuredAnnouncementsProvider);
    final events = ref.watch(eventsProvider);
    final articles = ref.watch(blogArticlesProvider);
    final member = ref.watch(memberProfileProvider);
    final textTheme = Theme.of(context).textTheme;

    final upcomingEvents = events.where((e) => !e.isPast).toList();
    final nextTicketEvent = upcomingEvents
        .where((e) => e.hasTicket)
        .cast<EventModel?>()
        .firstOrNull;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: AppSpacing.xl,
        title: const BrandWordmark(variant: BrandWordmarkVariant.appBar),
        actions: const [NotificationIconButton()],
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: AppSpacing.xxxl),
        children: [
          // Karşılama şeridi
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.xl,
              AppSpacing.lg,
              AppSpacing.xl,
              AppSpacing.md,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Merhaba, ${member.fullName.split(' ').first} 👋',
                        style: textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: AppColors.navy900,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Kampüsteki güncel etkinlik ve duyurular seni bekliyor.',
                        style: textTheme.bodySmall?.copyWith(
                          color: AppColors.gray600,
                        ),
                      ),
                    ],
                  ),
                ),
                InkWell(
                  onTap: () => context.push('/profile/qr-card'),
                  borderRadius: AppRadii.button,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 8,
                    ),
                    decoration: const BoxDecoration(
                      color: AppColors.navy900,
                      borderRadius: AppRadii.button,
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.badge_outlined,
                          size: 16,
                          color: AppColors.turquoise400,
                        ),
                        SizedBox(width: 5),
                        Text(
                          'Üye QR',
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: AppColors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Öne Çıkan Duyuru / Haber Slider Alanı
          FeaturedAnnouncementSlider(announcements: announcements),

          // Yaklaşan Aktif QR Bilet Hızlı Erişim Kartı
          if (nextTicketEvent != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.xl,
                AppSpacing.xl,
                AppSpacing.xl,
                0,
              ),
              child: _ActiveTicketBanner(
                event: nextTicketEvent,
                onTap: () =>
                    context.push('/events/${nextTicketEvent.id}/qr-ticket'),
              ),
            ),

          // Yaklaşan Etkinlikler Başlığı
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.xl,
              AppSpacing.xxl,
              AppSpacing.xl,
              AppSpacing.md,
            ),
            child: Row(
              children: [
                Text(
                  'Yaklaşan Etkinlikler',
                  style: textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: AppColors.navy900,
                  ),
                ),
                const Spacer(),
                TextButton(
                  onPressed: () => context.go('/events'),
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.electric600,
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                  ),
                  child: const Text(
                    'Tümünü Gör',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
          ),

          // Etkinlik Kartları Listesi
          Padding(
            padding: AppSpacing.pagePadding,
            child: Column(
              children: [
                for (int i = 0; i < upcomingEvents.length; i++) ...[
                  EventCard(
                    event: upcomingEvents[i],
                    onTap: () => context.push('/events/${upcomingEvents[i].id}'),
                    onQrTap: upcomingEvents[i].hasTicket
                        ? () => context.push(
                            '/events/${upcomingEvents[i].id}/qr-ticket',
                          )
                        : null,
                  ),
                  if (i < upcomingEvents.length - 1)
                    const SizedBox(height: AppSpacing.md),
                ],
              ],
            ),
          ),

          // Son Blog & Haberler Bölümü
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.xl,
              AppSpacing.xxl,
              AppSpacing.xl,
              AppSpacing.md,
            ),
            child: Row(
              children: [
                Text(
                  'Son Makaleler & Haberler',
                  style: textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: AppColors.navy900,
                  ),
                ),
                const Spacer(),
                TextButton(
                  onPressed: () => context.go('/blog'),
                  style: TextButton.styleFrom(
                    foregroundColor: AppColors.electric600,
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                  ),
                  child: const Text(
                    'Bloga Git',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
          ),

          SizedBox(
            height: 158,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: AppSpacing.pagePadding,
              itemCount: articles.take(4).length,
              separatorBuilder: (_, __) => const SizedBox(width: AppSpacing.md),
              itemBuilder: (context, index) {
                final article = articles[index];
                return _CompactArticleCard(
                  article: article,
                  onTap: () => context.push('/blog/${article.slug}'),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _ActiveTicketBanner extends StatelessWidget {
  const _ActiveTicketBanner({
    required this.event,
    required this.onTap,
  });

  final EventModel event;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadii.card,
        child: Container(
          padding: const EdgeInsets.all(AppSpacing.lg),
          decoration: BoxDecoration(
            gradient: AppColors.brandHeroGradient,
            borderRadius: AppRadii.card,
            boxShadow: AppColors.shadowSm,
          ),
          child: Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: const BoxDecoration(
                  color: AppColors.white,
                  borderRadius: AppRadii.button,
                ),
                child: const Icon(
                  Icons.qr_code_2_rounded,
                  size: 28,
                  color: AppColors.navy900,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 7,
                          height: 7,
                          decoration: const BoxDecoration(
                            color: AppColors.turquoise400,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'AKTİF QR BİLETİN',
                          style: textTheme.labelSmall?.copyWith(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.0,
                            color: AppColors.turquoise400,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      event.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.titleSmall?.copyWith(
                        color: AppColors.white,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${event.dateLabel} • ${event.timeLabel}',
                      style: textTheme.bodySmall?.copyWith(
                        color: AppColors.gray300,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 7,
                ),
                decoration: const BoxDecoration(
                  color: AppColors.electric600,
                  borderRadius: AppRadii.button,
                ),
                child: const Text(
                  'Aç',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppColors.white,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CompactArticleCard extends StatelessWidget {
  const _CompactArticleCard({
    required this.article,
    required this.onTap,
  });

  final BlogArticleModel article;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return SizedBox(
      width: 262,
      child: Material(
        color: AppColors.white,
        borderRadius: AppRadii.card,
        child: InkWell(
          onTap: onTap,
          borderRadius: AppRadii.card,
          child: Container(
            padding: const EdgeInsets.all(AppSpacing.lg),
            decoration: BoxDecoration(
              borderRadius: AppRadii.card,
              border: Border.all(color: AppColors.gray200),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    AppStatusBadge(
                      label: article.category,
                      tone: article.contentType == 'Haber'
                          ? AppBadgeTone.turquoise
                          : AppBadgeTone.electric,
                      icon: resolveTechIcon(article.iconKey),
                    ),
                    const Spacer(),
                    Text(
                      '${article.readMinutes} dk',
                      style: textTheme.bodySmall?.copyWith(
                        color: AppColors.gray400,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                Text(
                  article.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.titleSmall?.copyWith(
                    color: AppColors.navy900,
                    fontWeight: FontWeight.w700,
                    height: 1.35,
                  ),
                ),
                const Spacer(),
                Row(
                  children: [
                    Text(
                      article.authorName,
                      style: textTheme.bodySmall?.copyWith(
                        color: AppColors.gray600,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      article.publishedAtLabel,
                      style: textTheme.labelSmall?.copyWith(
                        color: AppColors.gray400,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
