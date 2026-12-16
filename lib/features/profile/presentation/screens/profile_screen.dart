// ============================================================================
// DOSYA: lib/features/profile/presentation/screens/profile_screen.dart
// GÖREV: Issue #8 — Üye Profili, Katılım Geçmişi ve Dijital QR Kart Ekranı
// TASARIM REFERANSI: Issue #5 Tasarım Sistemi & docs/design/NAVIGATION.md
// ============================================================================
//
// ÖĞRENME NOTU (Profil Ekranındaki Bölümler):
// 1. Üye Bilgi Kartı: Baş harf avatarı, ad soyad, bölüm/sınıf, komite rozeti, e-posta ve öğrenci no.
// 2. İstatistik Kartları: Katıldığı etkinlik, aktif bilet ve toplam başvuru sayısı.
// 3. Dijital QR Üye Kimlik Kartı: Dokunulduğunda `/profile/qr-card` tam ekran açılır.
// 4. Aktif Biletlerim & Geçmiş Etkinlik Katılımlarım listesi.
// 5. Hızlı Kısayollar (Bildirim Merkezi, Etkinlikler) ve Güvenli Oturum Kapatma.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/router/route_names.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/widgets/empty_view.dart';
import '../../../../shared/widgets/error_view.dart';
import '../../../../shared/widgets/loading_view.dart';
import '../../domain/member_profile.dart';
import '../providers/profile_controller.dart';
import '../widgets/digital_member_qr_card.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  /// Tam ekran QR kimlik kartı rotası (`docs/design/NAVIGATION.md` Bölüm 5).
  static const String qrCardRoutePath = '/profile/qr-card';

  Future<void> _confirmAndLogout(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Oturumu Kapat'),
        content: const Text(
          'Hesabınızdan çıkış yapmak istediğinize emin misiniz?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Vazgeç'),
          ),
          FilledButton(
            key: const Key('confirm_logout_button'),
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Çıkış Yap'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    await ref.read(profileControllerProvider.notifier).logout();
    if (context.mounted) {
      context.go(RouteNames.login);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileAsync = ref.watch(profileControllerProvider);

    return Scaffold(
      backgroundColor: ProfilePalette.gray50,
      appBar: AppBar(
        title: const Text('Üye Profili'),
        actions: [
          IconButton(
            key: const Key('profile_notifications_button'),
            tooltip: 'Bildirimler',
            icon: const Icon(Icons.notifications_outlined),
            onPressed: () => context.push(RouteNames.notifications),
          ),
        ],
      ),
      body: profileAsync.when(
        loading: () => const LoadingView(message: 'Profil yükleniyor...'),
        error: (error, _) {
          final isUnauthorized =
              error is ProfileException && error.isUnauthorized;
          return ErrorView(
            message: error.toString(),
            onRetry: isUnauthorized
                ? () => context.go(RouteNames.login)
                : () => ref
                      .read(profileControllerProvider.notifier)
                      .refreshProfile(),
          );
        },
        data: (member) {
          final activeTickets = member.activeRegistrations;
          final attendedEvents = member.attendedHistory;

          return RefreshIndicator(
            onRefresh: () =>
                ref.read(profileControllerProvider.notifier).refreshProfile(),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
              children: [
                // 1. Kullanıcı Bilgi Kartı
                _MemberInfoCard(member: member),
                const SizedBox(height: 12),

                // 2. Özet İstatistikler
                Row(
                  children: [
                    Expanded(
                      child: _StatCard(
                        value: '${attendedEvents.length}',
                        label: 'Katıldığı',
                        valueColor: ProfilePalette.successDark,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: _StatCard(
                        value: '${activeTickets.length}',
                        label: 'Aktif Bilet',
                        valueColor: ProfilePalette.electric600,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: _StatCard(
                        value: '${member.attendances.length}',
                        label: 'Toplam Kayıt',
                        valueColor: ProfilePalette.navy900,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // 3. Dijital QR Üye Kimlik Kartı
                const Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Dijital QR Üye Kimlik Kartı',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: ProfilePalette.navy900,
                        ),
                      ),
                    ),
                    Icon(
                      Icons.verified_user_outlined,
                      size: 18,
                      color: ProfilePalette.turquoise700,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                DigitalMemberQrCard(
                  member: member,
                  onExpand: () => context.push(qrCardRoutePath),
                ),

                // 4. Aktif Etkinlik Biletlerim
                if (activeTickets.isNotEmpty) ...[
                  const SizedBox(height: 24),
                  const Text(
                    'Aktif Etkinlik Biletlerim',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: ProfilePalette.navy900,
                    ),
                  ),
                  const SizedBox(height: 12),
                  for (final item in activeTickets) ...[
                    _AttendanceHistoryTile(
                      item: item,
                      onTap: () => context.go(RouteNames.events),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                  ],
                ],

                // 5. Geçmiş Etkinlik Katılımlarım
                const SizedBox(height: 24),
                Row(
                  children: [
                    const Expanded(
                      child: Text(
                        'Geçmiş Etkinlik Katılımlarım',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: ProfilePalette.navy900,
                        ),
                      ),
                    ),
                    _PillBadge(
                      label: '${attendedEvents.length} Etkinlik',
                      backgroundColor: ProfilePalette.successSurface,
                      textColor: ProfilePalette.successDark,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                if (attendedEvents.isEmpty)
                  const EmptyView(
                    message: 'Henüz tamamlanmış bir etkinlik katılımınız yok.',
                    icon: Icons.event_available_outlined,
                  )
                else
                  for (final item in attendedEvents) ...[
                    _AttendanceHistoryTile(
                      item: item,
                      onTap: () => context.go(RouteNames.events),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                  ],

                // 6. Hızlı Kısayollar & Güvenli Oturumu Kapat
                // (Material sarmalayıcısı ListTile dokunma efektinin görünmesini sağlar)
                const SizedBox(height: 20),
                Material(
                  color: ProfilePalette.white,
                  clipBehavior: Clip.antiAlias,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                    side: const BorderSide(color: ProfilePalette.gray200),
                  ),
                  child: Column(
                    children: [
                      ListTile(
                        onTap: () => context.push(RouteNames.notifications),
                        leading: _ShortcutIcon(
                          icon: Icons.notifications_outlined,
                          backgroundColor: ProfilePalette.electric50,
                          iconColor: ProfilePalette.electric600,
                        ),
                        title: const Text(
                          'Bildirim Merkezi',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: ProfilePalette.navy900,
                          ),
                        ),
                        subtitle: const Text(
                          'Duyuru ve etkinlik bildirimlerini görüntüle',
                          style: TextStyle(
                            fontSize: 12,
                            color: ProfilePalette.gray600,
                          ),
                        ),
                        trailing: const Icon(
                          Icons.chevron_right_rounded,
                          color: ProfilePalette.gray400,
                        ),
                      ),
                      const Divider(height: 1),
                      ListTile(
                        onTap: () => context.go(RouteNames.events),
                        leading: _ShortcutIcon(
                          icon: Icons.calendar_month_outlined,
                          backgroundColor: ProfilePalette.turquoise50,
                          iconColor: ProfilePalette.turquoise700,
                        ),
                        title: const Text(
                          'Etkinlikleri Keşfet',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: ProfilePalette.navy900,
                          ),
                        ),
                        subtitle: const Text(
                          'Yeni atölye ve buluşmalara başvur',
                          style: TextStyle(
                            fontSize: 12,
                            color: ProfilePalette.gray600,
                          ),
                        ),
                        trailing: const Icon(
                          Icons.chevron_right_rounded,
                          color: ProfilePalette.gray400,
                        ),
                      ),
                      const Divider(height: 1),
                      ListTile(
                        key: const Key('profile_logout_tile'),
                        onTap: () => _confirmAndLogout(context, ref),
                        leading: _ShortcutIcon(
                          icon: Icons.logout_rounded,
                          backgroundColor: ProfilePalette.errorSurface,
                          iconColor: ProfilePalette.error,
                        ),
                        title: const Text(
                          'Oturumu Kapat',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: ProfilePalette.error,
                          ),
                        ),
                        subtitle: const Text(
                          'Cihazdaki şifreli oturum anahtarlarını temizle',
                          style: TextStyle(
                            fontSize: 12,
                            color: ProfilePalette.gray600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _MemberInfoCard extends StatelessWidget {
  const _MemberInfoCard({required this.member});

  final MemberProfile member;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: ProfilePalette.white,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(color: ProfilePalette.gray200),
      ),
      child: Column(
        children: [
          Row(
            children: [
              // Baş harf avatarı
              Container(
                width: 60,
                height: 60,
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      ProfilePalette.navy900,
                      ProfilePalette.electric600,
                    ],
                  ),
                ),
                child: Text(
                  member.initials,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: ProfilePalette.white,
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
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: ProfilePalette.navy900,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${member.department} • ${member.gradeLabel}',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: ProfilePalette.gray600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        _PillBadge(
                          label: member.committee,
                          backgroundColor: ProfilePalette.electric100,
                          textColor: ProfilePalette.electric600,
                        ),
                        _PillBadge(
                          label: member.memberSince,
                          backgroundColor: ProfilePalette.navy50,
                          textColor: ProfilePalette.navy900,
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
          const SizedBox(height: 12),
          _MemberDetailRow(
            icon: Icons.mail_outline_rounded,
            label: 'Üniversite E-posta',
            value: member.email,
          ),
          const SizedBox(height: AppSpacing.sm),
          _MemberDetailRow(
            icon: Icons.badge_outlined,
            label: 'Öğrenci No • Üyelik Kodu',
            value: '${member.studentNumber} • ${member.membershipCode}',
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
    return Row(
      children: [
        Icon(icon, size: 18, color: ProfilePalette.gray400),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 11,
                  color: ProfilePalette.gray400,
                ),
              ),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: ProfilePalette.navy900,
                ),
              ),
            ],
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
    required this.valueColor,
  });

  final String value;
  final String label;
  final Color valueColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 10),
      decoration: BoxDecoration(
        color: ProfilePalette.white,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        border: Border.all(color: ProfilePalette.gray200),
      ),
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w800,
              color: valueColor,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: ProfilePalette.gray600,
            ),
          ),
        ],
      ),
    );
  }
}

class _AttendanceHistoryTile extends StatelessWidget {
  const _AttendanceHistoryTile({required this.item, required this.onTap});

  final EventAttendanceItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isAttended = item.isAttended;
    final radius = BorderRadius.circular(AppSpacing.radiusLg);

    return Material(
      color: ProfilePalette.white,
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: const BorderSide(color: ProfilePalette.gray200),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: isAttended
                      ? ProfilePalette.successSurface
                      : ProfilePalette.electric50,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                ),
                child: Icon(
                  isAttended
                      ? Icons.verified_rounded
                      : Icons.confirmation_number_outlined,
                  color: isAttended
                      ? ProfilePalette.success
                      : ProfilePalette.electric600,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.eventTitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: ProfilePalette.navy900,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${item.dateLabel} • ${item.location}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        color: ProfilePalette.gray600,
                      ),
                    ),
                    const SizedBox(height: 6),
                    _PillBadge(
                      label: isAttended ? 'Katıldı' : 'Kayıtlı',
                      backgroundColor: isAttended
                          ? ProfilePalette.successSurface
                          : ProfilePalette.electric100,
                      textColor: isAttended
                          ? ProfilePalette.successDark
                          : ProfilePalette.electric600,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const Icon(
                Icons.chevron_right_rounded,
                color: ProfilePalette.gray400,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PillBadge extends StatelessWidget {
  const _PillBadge({
    required this.label,
    required this.backgroundColor,
    required this.textColor,
  });

  final String label;
  final Color backgroundColor;
  final Color textColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: textColor,
        ),
      ),
    );
  }
}

class _ShortcutIcon extends StatelessWidget {
  const _ShortcutIcon({
    required this.icon,
    required this.backgroundColor,
    required this.iconColor,
  });

  final IconData icon;
  final Color backgroundColor;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 38,
      height: 38,
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
      ),
      child: Icon(icon, color: iconColor, size: 20),
    );
  }
}
