import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/data/mock_app_state.dart';
import '../../../../shared/models/app_models.dart';
import '../../../../shared/widgets/app_status_badge.dart';
import '../../../../shared/widgets/notification_icon_button.dart';
import '../widgets/digital_member_qr_card.dart';

/// Modül 4 (Bölüm 2): Kullanıcı bilgileri, Dijital QR Üye Kimlik Kartı ve geçmiş etkinlik katılım listesi içeren Profil ekranı.
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final member = ref.watch(memberProfileProvider);
    final events = ref.watch(eventsProvider);
    final bookmarks = ref.watch(bookmarkedArticlesProvider);
    final unreadNotifications = ref.watch(unreadNotificationCountProvider);
    final textTheme = Theme.of(context).textTheme;

    final registeredUpcoming = events
        .where(
          (e) =>
              !e.isPast && e.status == EventRegistrationStatus.registered,
        )
        .toList();
    final attendedEvents = events
        .where((e) => e.status == EventRegistrationStatus.attended)
        .toList();

    return Scaffold(
      appBar: AppBar(
        titleSpacing: AppSpacing.xl,
        title: const Text('Üye Profili'),
        actions: const [NotificationIconButton()],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.xl,
          AppSpacing.lg,
          AppSpacing.xl,
          AppSpacing.xxxl,
        ),
        children: [
          // Kullanıcı Bilgi Kartı
          Container(
            padding: const EdgeInsets.all(AppSpacing.lg),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: AppRadii.card,
              border: Border.all(color: AppColors.gray200),
              boxShadow: AppColors.shadowSm,
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Container(
                      width: 60,
                      height: 60,
                      decoration: const BoxDecoration(
                        gradient: AppColors.deepTechGradient,
                        shape: BoxShape.circle,
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        member.initials,
                        style: textTheme.titleLarge?.copyWith(
                          color: AppColors.white,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            member.fullName,
                            style: textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: AppColors.navy900,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${member.department} • ${member.gradeLabel}',
                            style: textTheme.bodySmall?.copyWith(
                              color: AppColors.gray600,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: [
                              AppStatusBadge(
                                label: member.committee,
                                tone: AppBadgeTone.electric,
                              ),
                              AppStatusBadge(
                                label: member.memberSince,
                                tone: AppBadgeTone.navy,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                const Divider(height: 1),
                const SizedBox(height: AppSpacing.md),
                _MemberDetailRow(
                  icon: Icons.mail_outline_rounded,
                  label: 'Üniversite E-posta',
                  value: member.email,
                ),
                const SizedBox(height: AppSpacing.sm),
                _MemberDetailRow(
                  icon: Icons.school_outlined,
                  label: 'Fakülte / Öğrenci No',
                  value: '${member.faculty} • ${member.studentNumber}',
                ),
              ],
            ),
          ),

          // Özet İstatistikler
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Expanded(
                child: _StatCard(
                  value: '${attendedEvents.length}',
                  label: 'Katıldığı',
                  color: AppColors.successText,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: _StatCard(
                  value: '${registeredUpcoming.length}',
                  label: 'Aktif Bilet',
                  color: AppColors.electric600,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: _StatCard(
                  value: '${bookmarks.length}',
                  label: 'Kayıtlı Yazı',
                  color: AppColors.navy900,
                ),
              ),
            ],
          ),

          // Dijital QR Üye Kimlik Kartı
          const SizedBox(height: AppSpacing.xxl),
          Row(
            children: [
              Text(
                'Dijital QR Üye Kimlik Kartı',
                style: textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: AppColors.navy900,
                ),
              ),
              const Spacer(),
              const Icon(
                Icons.verified_user_outlined,
                size: 18,
                color: AppColors.turquoise700,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          DigitalMemberQrCard(
            member: member,
            onExpand: () => context.push('/profile/qr-card'),
          ),

          // Aktif QR Biletlerim (Kayıtlı Yaklaşan Etkinlikler)
          if (registeredUpcoming.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.xxl),
            Text(
              'Aktif Etkinlik Biletlerim',
              style: textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
                color: AppColors.navy900,
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            for (final event in registeredUpcoming) ...[
              _AttendanceHistoryTile(
                event: event,
                onOpenTicket: () =>
                    context.push('/events/${event.id}/qr-ticket'),
                onOpenDetail: () => context.push('/events/${event.id}'),
              ),
              const SizedBox(height: AppSpacing.sm),
            ],
          ],

          // Geçmiş Etkinlik Katılım Listesi
          const SizedBox(height: AppSpacing.xxl),
          Row(
            children: [
              Text(
                'Geçmiş Etkinlik Katılımlarım',
                style: textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: AppColors.navy900,
                ),
              ),
              const Spacer(),
              AppStatusBadge(
                label: '${attendedEvents.length} Etkinlik',
                tone: AppBadgeTone.success,
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          for (final event in attendedEvents) ...[
            _AttendanceHistoryTile(
              event: event,
              onOpenTicket: () => context.push('/events/${event.id}/qr-ticket'),
              onOpenDetail: () => context.push('/events/${event.id}'),
            ),
            const SizedBox(height: AppSpacing.sm),
          ],

          // Hızlı Kısayollar (Bildirim Merkezi & Blog Kayıtları)
          const SizedBox(height: AppSpacing.xl),
          Material(
            color: AppColors.white,
            clipBehavior: Clip.antiAlias,
            shape: const RoundedRectangleBorder(
              borderRadius: AppRadii.card,
              side: BorderSide(color: AppColors.gray200),
            ),
            child: Column(
              children: [
                ListTile(
                  onTap: () => context.push('/notifications'),
                  leading: Container(
                    width: 38,
                    height: 38,
                    decoration: const BoxDecoration(
                      color: AppColors.electric50,
                      borderRadius: AppRadii.button,
                    ),
                    child: const Icon(
                      Icons.notifications_outlined,
                      color: AppColors.electric600,
                      size: 20,
                    ),
                  ),
                  title: Text(
                    'Bildirim Merkezi',
                    style: textTheme.titleSmall?.copyWith(
                      color: AppColors.navy900,
                    ),
                  ),
                  subtitle: Text(
                    unreadNotifications > 0
                        ? '$unreadNotifications okunmamış bildirim'
                        : 'Tüm bildirimler okundu',
                    style: textTheme.bodySmall,
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (unreadNotifications > 0)
                        AppStatusBadge(
                          label: '$unreadNotifications',
                          tone: AppBadgeTone.error,
                          solid: true,
                        ),
                      const SizedBox(width: 4),
                      const Icon(
                        Icons.chevron_right_rounded,
                        color: AppColors.gray400,
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  onTap: () => context.go('/blog'),
                  leading: Container(
                    width: 38,
                    height: 38,
                    decoration: const BoxDecoration(
                      color: AppColors.turquoise50,
                      borderRadius: AppRadii.button,
                    ),
                    child: const Icon(
                      Icons.bookmark_outline_rounded,
                      color: AppColors.turquoise700,
                      size: 20,
                    ),
                  ),
                  title: Text(
                    'Kaydettiğim Makaleler',
                    style: textTheme.titleSmall?.copyWith(
                      color: AppColors.navy900,
                    ),
                  ),
                  subtitle: Text(
                    '${bookmarks.length} teknik yazı okuma listende',
                    style: textTheme.bodySmall,
                  ),
                  trailing: const Icon(
                    Icons.chevron_right_rounded,
                    color: AppColors.gray400,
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

class _MemberDetailRow extends StatelessWidget {
  const _MemberDetailRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Row(
      children: [
        Icon(icon, size: 17, color: AppColors.gray400),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Text(
            value,
            style: textTheme.bodySmall?.copyWith(
              color: AppColors.gray600,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.value,
    required this.label,
    required this.color,
  });

  final String value;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.symmetric(
        vertical: AppSpacing.md,
        horizontal: AppSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: AppRadii.card,
        border: Border.all(color: AppColors.gray200),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: textTheme.labelSmall?.copyWith(
              color: AppColors.gray600,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _AttendanceHistoryTile extends StatelessWidget {
  const _AttendanceHistoryTile({
    required this.event,
    required this.onOpenTicket,
    required this.onOpenDetail,
  });

  final EventModel event;
  final VoidCallback onOpenTicket;
  final VoidCallback onOpenDetail;

  @override
  Widget build(BuildContext context) {
    final isAttended = event.status == EventRegistrationStatus.attended;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: AppRadii.card,
        border: Border.all(color: AppColors.gray200),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: AppRadii.card,
        child: InkWell(
          onTap: onOpenDetail,
          borderRadius: AppRadii.card,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: isAttended
                        ? AppColors.successSurface
                        : AppColors.electric50,
                    borderRadius: AppRadii.button,
                  ),
                  child: Icon(
                    isAttended
                        ? Icons.verified_rounded
                        : Icons.confirmation_number_outlined,
                    color: isAttended
                        ? AppColors.success
                        : AppColors.electric600,
                    size: 22,
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        event.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.titleSmall?.copyWith(
                          color: AppColors.navy900,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        '${event.dateLabel} • ${event.location}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.bodySmall?.copyWith(
                          color: AppColors.gray600,
                        ),
                      ),
                      const SizedBox(height: 6),
                      AppStatusBadge(
                        label: isAttended ? 'Katıldı' : 'Kayıtlı',
                        tone: isAttended
                            ? AppBadgeTone.success
                            : AppBadgeTone.electric,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                IconButton(
                  tooltip: 'QR Bileti Aç',
                  onPressed: onOpenTicket,
                  style: IconButton.styleFrom(
                    backgroundColor: AppColors.navy50,
                    foregroundColor: AppColors.navy900,
                  ),
                  icon: const Icon(Icons.qr_code_2_rounded, size: 22),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
