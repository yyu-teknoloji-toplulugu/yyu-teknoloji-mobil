import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/data/icon_helper.dart';
import '../../../../shared/data/mock_app_state.dart';
import '../../../../shared/models/app_models.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_status_badge.dart';
import '../../../../shared/widgets/tech_visual_banner.dart';
import '../widgets/event_registration_sheet.dart';

/// Etkinlik Detay Sayfası: tarih, konum, kontenjan, program akışı ve tek tıkla kayıt / QR bilet geçişi.
class EventDetailScreen extends ConsumerWidget {
  const EventDetailScreen({
    super.key,
    required this.eventId,
  });

  final String eventId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final events = ref.watch(eventsProvider);
    final event = events
        .where((e) => e.id == eventId)
        .cast<EventModel?>()
        .firstOrNull;

    if (event == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Etkinlik Detayı')),
        body: const Center(child: Text('Etkinlik bulunamadı.')),
      );
    }

    final textTheme = Theme.of(context).textTheme;
    final quotaColor = event.isFull
        ? AppColors.error
        : event.isAlmostFull
        ? AppColors.warning
        : AppColors.electric600;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Etkinlik Detayı'),
        actions: [
          if (event.hasTicket)
            IconButton(
              tooltip: 'QR Bileti Göster',
              onPressed: () => context.push('/events/${event.id}/qr-ticket'),
              icon: const Icon(
                Icons.qr_code_2_rounded,
                color: AppColors.electric600,
              ),
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 120),
        children: [
          // Görsel hero başlık alanı
          TechVisualBanner(
            height: 200,
            theme: event.visualTheme,
            icon: resolveTechIcon(event.iconKey),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.xl),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.xs,
                    children: [
                      AppStatusBadge(
                        label: event.category,
                        tone: AppBadgeTone.turquoise,
                        solid: true,
                      ),
                      if (event.status == EventRegistrationStatus.registered)
                        const AppStatusBadge(
                          label: 'Kayıtlı',
                          tone: AppBadgeTone.electric,
                          icon: Icons.confirmation_number_outlined,
                          solid: true,
                        )
                      else if (event.status == EventRegistrationStatus.attended)
                        const AppStatusBadge(
                          label: 'Katıldı',
                          tone: AppBadgeTone.success,
                          icon: Icons.verified_rounded,
                          solid: true,
                        ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    event.title,
                    style: textTheme.headlineMedium?.copyWith(
                      color: AppColors.white,
                      fontWeight: FontWeight.w700,
                      height: 1.25,
                    ),
                  ),
                ],
              ),
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Temel bilgi kartları (Tarih, Konum, Düzenleyen, Kontenjan)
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
                      _DetailInfoRow(
                        icon: Icons.calendar_today_rounded,
                        label: 'Tarih & Saat',
                        value: '${event.dateLabel} • ${event.timeLabel}',
                      ),
                      const Divider(height: 22),
                      _DetailInfoRow(
                        icon: Icons.location_on_outlined,
                        label: 'Konum',
                        value: event.location,
                        subvalue: event.locationDetail,
                      ),
                      const Divider(height: 22),
                      _DetailInfoRow(
                        icon: Icons.mic_none_rounded,
                        label: 'Konuşmacı / Ekip',
                        value: event.speaker,
                        subvalue: event.organizer,
                      ),
                      const Divider(height: 22),
                      Row(
                        children: [
                          Container(
                            width: 38,
                            height: 38,
                            decoration: const BoxDecoration(
                              color: AppColors.electric50,
                              borderRadius: AppRadii.button,
                            ),
                            child: Icon(
                              Icons.people_outline_rounded,
                              size: 20,
                              color: quotaColor,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.md),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Text(
                                      'Kontenjan Durumu',
                                      style: textTheme.labelMedium?.copyWith(
                                        color: AppColors.navy900,
                                      ),
                                    ),
                                    const Spacer(),
                                    Text(
                                      '${event.registeredCount} / ${event.quota} Kişi',
                                      style: textTheme.labelMedium?.copyWith(
                                        color: quotaColor,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                ClipRRect(
                                  borderRadius: AppRadii.pill,
                                  child: LinearProgressIndicator(
                                    value: event.fillRatio,
                                    minHeight: 7,
                                    backgroundColor: AppColors.gray200,
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                      quotaColor,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  event.isPast
                                      ? 'Bu etkinlik tamamlandı.'
                                      : event.isFull
                                      ? 'Kontenjan doldu.'
                                      : 'Kalan boş kontenjan: ${event.remainingQuota} kişi',
                                  style: textTheme.bodySmall?.copyWith(
                                    color: AppColors.gray600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                // Etkinlik hakkında
                const SizedBox(height: AppSpacing.xxl),
                Text(
                  'Etkinlik Hakkında',
                  style: textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: AppColors.navy900,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  event.description,
                  style: textTheme.bodyLarge?.copyWith(
                    color: AppColors.gray600,
                    height: 1.6,
                  ),
                ),

                // Kazanımlar / Öne Çıkanlar
                const SizedBox(height: AppSpacing.xxl),
                Text(
                  'Öne Çıkan Kazanımlar',
                  style: textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: AppColors.navy900,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Container(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: AppRadii.card,
                    border: Border.all(color: AppColors.gray200),
                  ),
                  child: Column(
                    children: [
                      for (int i = 0; i < event.highlights.length; i++) ...[
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Padding(
                              padding: EdgeInsets.only(top: 2),
                              child: Icon(
                                Icons.check_circle_rounded,
                                size: 18,
                                color: AppColors.turquoise700,
                              ),
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Expanded(
                              child: Text(
                                event.highlights[i],
                                style: textTheme.bodyMedium?.copyWith(
                                  color: AppColors.gray900,
                                ),
                              ),
                            ),
                          ],
                        ),
                        if (i < event.highlights.length - 1)
                          const SizedBox(height: AppSpacing.md),
                      ],
                    ],
                  ),
                ),

                // Program Akışı
                const SizedBox(height: AppSpacing.xxl),
                Text(
                  'Program Akışı',
                  style: textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: AppColors.navy900,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Container(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: AppRadii.card,
                    border: Border.all(color: AppColors.gray200),
                  ),
                  child: Column(
                    children: [
                      for (int i = 0; i < event.schedule.length; i++) ...[
                        Row(
                          children: [
                            Container(
                              width: 58,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 5,
                              ),
                              decoration: const BoxDecoration(
                                color: AppColors.navy50,
                                borderRadius: AppRadii.badge,
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                event.schedule[i].time,
                                style: textTheme.labelMedium?.copyWith(
                                  color: AppColors.navy900,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            const SizedBox(width: AppSpacing.md),
                            Expanded(
                              child: Text(
                                event.schedule[i].title,
                                style: textTheme.bodyMedium?.copyWith(
                                  color: AppColors.gray900,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                        ),
                        if (i < event.schedule.length - 1)
                          const Divider(height: 20),
                      ],
                    ],
                  ),
                ),

                // Kayıt iptali (yalnızca gelecekteki kayıtlı etkinliklerde)
                if (event.status == EventRegistrationStatus.registered &&
                    !event.isPast) ...[
                  const SizedBox(height: AppSpacing.lg),
                  Center(
                    child: TextButton.icon(
                      onPressed: () => _confirmCancelDialog(context, ref, event),
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.errorText,
                      ),
                      icon: const Icon(Icons.cancel_outlined, size: 18),
                      label: const Text('Etkinlik Kaydımı İptal Et'),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.xl,
            AppSpacing.md,
            AppSpacing.xl,
            AppSpacing.md,
          ),
          decoration: BoxDecoration(
            color: AppColors.white,
            border: const Border(top: BorderSide(color: AppColors.gray200)),
            boxShadow: AppColors.shadowNav,
          ),
          child: event.hasTicket
              ? AppButton(
                  label: event.status == EventRegistrationStatus.attended
                      ? 'Katılım QR Biletini Görüntüle'
                      : 'Kayıt QR Biletimi Görüntüle',
                  icon: Icons.qr_code_2_rounded,
                  variant: AppButtonVariant.secondary,
                  onPressed: () =>
                      context.push('/events/${event.id}/qr-ticket'),
                )
              : AppButton(
                  label: event.isFull
                      ? 'Kontenjan Doldu'
                      : 'Tek Tıkla Kayıt Ol',
                  icon: Icons.bolt_rounded,
                  onPressed: event.isFull || event.isPast
                      ? null
                      : () => EventRegistrationSheet.show(context, event),
                ),
        ),
      ),
    );
  }

  Future<void> _confirmCancelDialog(
    BuildContext context,
    WidgetRef ref,
    EventModel event,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Kaydı İptal Et'),
        content: Text(
          '${event.title} etkinliğindeki kaydını ve QR biletini iptal etmek istediğine emin misin?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Vazgeç'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: const Text('Kaydı İptal Et'),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      ref.read(eventsProvider.notifier).cancelRegistration(event.id);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Etkinlik kaydın iptal edildi.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }
}

class _DetailInfoRow extends StatelessWidget {
  const _DetailInfoRow({
    required this.icon,
    required this.label,
    required this.value,
    this.subvalue,
  });

  final IconData icon;
  final String label;
  final String value;
  final String? subvalue;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 38,
          height: 38,
          decoration: const BoxDecoration(
            color: AppColors.navy50,
            borderRadius: AppRadii.button,
          ),
          child: Icon(icon, size: 20, color: AppColors.navy900),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: textTheme.bodySmall?.copyWith(color: AppColors.gray400),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: textTheme.titleSmall?.copyWith(
                  color: AppColors.navy900,
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (subvalue != null) ...[
                const SizedBox(height: 2),
                Text(
                  subvalue!,
                  style: textTheme.bodySmall?.copyWith(color: AppColors.gray600),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
