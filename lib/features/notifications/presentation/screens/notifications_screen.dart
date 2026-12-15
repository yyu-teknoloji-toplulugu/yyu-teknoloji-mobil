import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/data/mock_app_state.dart';
import '../../../../shared/models/app_models.dart';
import '../../../../shared/widgets/app_empty_state.dart';
import '../../../../shared/widgets/app_status_badge.dart';

/// Modül 4 (Bölüm 1): Okundu/okunmadı durumu net biçimde ayrıştırılan Bildirim Merkezi ekranı.
class NotificationsScreen extends ConsumerStatefulWidget {
  const NotificationsScreen({super.key});

  @override
  ConsumerState<NotificationsScreen> createState() =>
      _NotificationsScreenState();
}

class _NotificationsScreenState extends ConsumerState<NotificationsScreen> {
  static const List<String> _filters = [
    'Tümü',
    'Okunmamış',
    'Etkinlik',
    'Duyuru',
    'Makale',
  ];

  String _selectedFilter = 'Tümü';

  @override
  Widget build(BuildContext context) {
    final notifications = ref.watch(notificationsProvider);
    final unreadCount = ref.watch(unreadNotificationCountProvider);
    final textTheme = Theme.of(context).textTheme;

    final filtered = notifications.where((item) {
      return switch (_selectedFilter) {
        'Tümü' => true,
        'Okunmamış' => !item.isRead,
        'Etkinlik' => item.category == NotificationCategory.event,
        'Duyuru' => item.category == NotificationCategory.announcement,
        'Makale' => item.category == NotificationCategory.article,
        _ => true,
      };
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            const Text('Bildirim Merkezi'),
            if (unreadCount > 0) ...[
              const SizedBox(width: AppSpacing.sm),
              AppStatusBadge(
                label: '$unreadCount Yeni',
                tone: AppBadgeTone.electric,
              ),
            ],
          ],
        ),
        actions: [
          if (unreadCount > 0)
            TextButton(
              onPressed: () {
                ref.read(notificationsProvider.notifier).markAllAsRead();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Tüm bildirimler okundu olarak işaretlendi.'),
                    behavior: SnackBarBehavior.floating,
                    duration: Duration(seconds: 2),
                  ),
                );
              },
              style: TextButton.styleFrom(
                foregroundColor: AppColors.electric600,
              ),
              child: const Text(
                'Tümünü Oku',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
        ],
      ),
      body: Column(
        children: [
          // Filtre çipleri
          Container(
            color: AppColors.white,
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
            child: SizedBox(
              height: 36,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: AppSpacing.pagePadding,
                itemCount: _filters.length,
                separatorBuilder: (_, __) =>
                    const SizedBox(width: AppSpacing.sm),
                itemBuilder: (context, index) {
                  final filter = _filters[index];
                  final isSelected = filter == _selectedFilter;
                  return ChoiceChip(
                    label: Text(filter),
                    selected: isSelected,
                    showCheckmark: false,
                    onSelected: (_) => setState(() => _selectedFilter = filter),
                    backgroundColor: AppColors.white,
                    selectedColor: AppColors.navy900,
                    side: BorderSide(
                      color: isSelected ? AppColors.navy900 : AppColors.gray200,
                    ),
                    shape: const StadiumBorder(),
                    labelStyle: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: isSelected ? AppColors.white : AppColors.gray600,
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                  );
                },
              ),
            ),
          ),
          const Divider(height: 1),

          Expanded(
            child: filtered.isEmpty
                ? AppEmptyState(
                    icon: Icons.notifications_none_rounded,
                    title: _selectedFilter == 'Okunmamış'
                        ? 'Okunmamış bildirimin yok'
                        : 'Bu kategoride bildirim yok',
                    description:
                        'Yeni etkinlikler, QR bilet güncellemeleri ve duyurular geldiğinde burada görünecek.',
                    actionLabel: _selectedFilter == 'Tümü'
                        ? null
                        : 'Tüm Bildirimleri Gör',
                    onAction: _selectedFilter == 'Tümü'
                        ? null
                        : () => setState(() => _selectedFilter = 'Tümü'),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.xl,
                      AppSpacing.lg,
                      AppSpacing.xl,
                      AppSpacing.xxxl,
                    ),
                    itemCount: filtered.length,
                    separatorBuilder: (_, __) =>
                        const SizedBox(height: AppSpacing.md),
                    itemBuilder: (context, index) {
                      final item = filtered[index];
                      return _NotificationCard(
                        notification: item,
                        textTheme: textTheme,
                        onTap: () {
                          ref
                              .read(notificationsProvider.notifier)
                              .markAsRead(item.id);
                          if (item.targetRoute != null) {
                            context.push(item.targetRoute!);
                          }
                        },
                        onToggleRead: () => ref
                            .read(notificationsProvider.notifier)
                            .toggleRead(item.id),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class _NotificationCard extends StatelessWidget {
  const _NotificationCard({
    required this.notification,
    required this.textTheme,
    required this.onTap,
    required this.onToggleRead,
  });

  final AppNotificationModel notification;
  final TextTheme textTheme;
  final VoidCallback onTap;
  final VoidCallback onToggleRead;

  @override
  Widget build(BuildContext context) {
    final isUnread = !notification.isRead;

    final (IconData icon, Color iconBg, Color iconColor, String catLabel) =
        switch (notification.category) {
          NotificationCategory.event => (
              Icons.confirmation_number_outlined,
              AppColors.electric100,
              AppColors.electric600,
              'Etkinlik',
            ),
          NotificationCategory.announcement => (
              Icons.campaign_outlined,
              AppColors.turquoise100,
              AppColors.turquoise700,
              'Duyuru',
            ),
          NotificationCategory.article => (
              Icons.article_outlined,
              AppColors.navy100,
              AppColors.navy900,
              'Makale',
            ),
          NotificationCategory.system => (
              Icons.verified_user_outlined,
              AppColors.successSurface,
              AppColors.successText,
              'Üyelik',
            ),
        };

    return Container(
      decoration: BoxDecoration(
        color: isUnread ? AppColors.electric50 : AppColors.white,
        borderRadius: AppRadii.card,
        border: Border.all(
          color: isUnread ? AppColors.infoBorder : AppColors.gray200,
          width: isUnread ? 1.3 : 1,
        ),
        boxShadow: isUnread ? AppColors.shadowSm : null,
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: AppRadii.card,
        child: InkWell(
          onTap: onTap,
          borderRadius: AppRadii.card,
          child: Padding(
            padding: AppSpacing.cardPadding,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Kategori ikonu + okunmadı nokta göstergesi
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: iconBg,
                        borderRadius: AppRadii.button,
                      ),
                      child: Icon(icon, size: 22, color: iconColor),
                    ),
                    if (isUnread)
                      Positioned(
                        top: -3,
                        right: -3,
                        child: Container(
                          width: 11,
                          height: 11,
                          decoration: BoxDecoration(
                            color: AppColors.electric600,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: AppColors.white,
                              width: 2,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(width: AppSpacing.md),

                // Metin ve aksiyon alanı
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            catLabel,
                            style: textTheme.labelSmall?.copyWith(
                              color: iconColor,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            '•  ${notification.timeAgo}',
                            style: textTheme.labelSmall?.copyWith(
                              color: AppColors.gray400,
                            ),
                          ),
                          const Spacer(),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: isUnread
                                  ? AppColors.electric600
                                  : AppColors.gray100,
                              borderRadius: AppRadii.pill,
                            ),
                            child: Text(
                              isUnread ? 'Okunmadı' : 'Okundu',
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: isUnread
                                    ? AppColors.white
                                    : AppColors.gray400,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        notification.title,
                        style: textTheme.titleSmall?.copyWith(
                          fontWeight: isUnread
                              ? FontWeight.w700
                              : FontWeight.w600,
                          color: isUnread
                              ? AppColors.navy900
                              : AppColors.gray600,
                          height: 1.3,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        notification.body,
                        style: textTheme.bodySmall?.copyWith(
                          color: AppColors.gray600,
                          height: 1.45,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Row(
                        children: [
                          if (notification.actionLabel != null)
                            Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  notification.actionLabel!,
                                  style: textTheme.labelMedium?.copyWith(
                                    color: AppColors.electric600,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(width: 3),
                                const Icon(
                                  Icons.arrow_forward_ios_rounded,
                                  size: 11.5,
                                  color: AppColors.electric600,
                                ),
                              ],
                            ),
                          const Spacer(),
                          InkWell(
                            onTap: onToggleRead,
                            borderRadius: AppRadii.badge,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 3,
                              ),
                              child: Text(
                                isUnread
                                    ? 'Okundu işaretle'
                                    : 'Okunmadı işaretle',
                                style: textTheme.labelSmall?.copyWith(
                                  color: AppColors.gray400,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
