import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/data/icon_helper.dart';
import '../../../../shared/models/app_models.dart';
import '../../../../shared/widgets/app_status_badge.dart';

/// Tarih, konum, kontenjan çubuğu ve katılım durumu içeren etkinlik kartı.
class EventCard extends StatelessWidget {
  const EventCard({
    super.key,
    required this.event,
    required this.onTap,
    this.onQrTap,
  });

  final EventModel event;
  final VoidCallback onTap;
  final VoidCallback? onQrTap;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    final Widget statusBadge = switch (event.status) {
      EventRegistrationStatus.attended => const AppStatusBadge(
        label: 'Katıldı',
        tone: AppBadgeTone.success,
        icon: Icons.verified_rounded,
      ),
      EventRegistrationStatus.registered => const AppStatusBadge(
        label: 'Kayıtlı',
        tone: AppBadgeTone.electric,
        icon: Icons.confirmation_number_outlined,
      ),
      EventRegistrationStatus.open =>
        event.isFull
            ? const AppStatusBadge(
                label: 'Kontenjan Dolu',
                tone: AppBadgeTone.error,
              )
            : event.isAlmostFull
            ? AppStatusBadge(
                label: 'Son ${event.remainingQuota} Kişi',
                tone: AppBadgeTone.warning,
                icon: Icons.local_fire_department_rounded,
              )
            : const AppStatusBadge(
                label: 'Kayıt Açık',
                tone: AppBadgeTone.turquoise,
              ),
    };

    final Color progressColor = event.isFull
        ? AppColors.error
        : event.isAlmostFull
        ? AppColors.warning
        : AppColors.electric600;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: AppRadii.card,
        border: Border.all(color: AppColors.gray200),
        boxShadow: AppColors.shadowSm,
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: AppRadii.card,
        child: InkWell(
          onTap: onTap,
          borderRadius: AppRadii.card,
          child: Padding(
            padding: AppSpacing.cardPadding,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Üst rozet satırı: kategori + durum
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: const BoxDecoration(
                        color: AppColors.navy50,
                        borderRadius: AppRadii.pill,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            resolveTechIcon(event.iconKey),
                            size: 13.5,
                            color: AppColors.navy900,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            event.category,
                            style: textTheme.labelMedium?.copyWith(
                              fontSize: 11.5,
                              color: AppColors.navy900,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Spacer(),
                    statusBadge,
                  ],
                ),
                const SizedBox(height: AppSpacing.md),

                // Etkinlik başlığı ve kısa açıklama
                Text(
                  event.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: AppColors.navy900,
                    height: 1.3,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  event.shortDescription,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.bodySmall?.copyWith(
                    color: AppColors.gray600,
                    height: 1.45,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),

                // Tarih & Konum satırları
                _MetaRow(
                  icon: Icons.calendar_today_rounded,
                  text: '${event.dateLabel} • ${event.timeLabel}',
                ),
                const SizedBox(height: 6),
                _MetaRow(
                  icon: Icons.location_on_outlined,
                  text: event.location,
                ),
                const SizedBox(height: AppSpacing.md),

                // Kontenjan ilerleme alanı
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.gray50,
                    borderRadius: AppRadii.button,
                    border: Border.all(color: AppColors.gray100),
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.people_outline_rounded,
                            size: 15,
                            color: AppColors.gray600,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'Kontenjan',
                            style: textTheme.bodySmall?.copyWith(
                              fontWeight: FontWeight.w600,
                              color: AppColors.navy900,
                            ),
                          ),
                          const Spacer(),
                          Text(
                            '${event.registeredCount} / ${event.quota} Kişi',
                            style: textTheme.labelMedium?.copyWith(
                              color: progressColor,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 7),
                      ClipRRect(
                        borderRadius: AppRadii.pill,
                        child: LinearProgressIndicator(
                          value: event.fillRatio,
                          minHeight: 6,
                          backgroundColor: AppColors.gray200,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            progressColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.md),

                // Alt aksiyon satırı
                Row(
                  children: [
                    if (event.hasTicket && onQrTap != null)
                      TextButton.icon(
                        onPressed: onQrTap,
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          backgroundColor: AppColors.navy900,
                          foregroundColor: AppColors.white,
                          shape: const RoundedRectangleBorder(
                            borderRadius: AppRadii.button,
                          ),
                        ),
                        icon: const Icon(Icons.qr_code_2_rounded, size: 17),
                        label: const Text(
                          'QR Bileti Aç',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      )
                    else
                      Text(
                        event.organizer,
                        style: textTheme.bodySmall?.copyWith(
                          color: AppColors.gray400,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    const Spacer(),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          event.hasTicket ? 'Detaylar' : 'İncele & Kayıt Ol',
                          style: textTheme.labelMedium?.copyWith(
                            color: AppColors.electric600,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(width: 4),
                        const Icon(
                          Icons.arrow_forward_ios_rounded,
                          size: 13,
                          color: AppColors.electric600,
                        ),
                      ],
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

class _MetaRow extends StatelessWidget {
  const _MetaRow({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 15.5, color: AppColors.gray400),
        const SizedBox(width: 7),
        Expanded(
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: AppColors.gray600,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }
}
