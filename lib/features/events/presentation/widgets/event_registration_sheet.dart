import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/data/mock_app_state.dart';
import '../../../../shared/models/app_models.dart';
import '../../../../shared/widgets/app_button.dart';
import '../../../../shared/widgets/app_status_badge.dart';

/// Etkinlik Detay sayfasından açılan "Tek Tıkla Kayıt Onay Modalı (BottomSheet)".
class EventRegistrationSheet extends ConsumerStatefulWidget {
  const EventRegistrationSheet({
    super.key,
    required this.event,
  });

  final EventModel event;

  static Future<void> show(BuildContext context, EventModel event) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: AppColors.white,
      builder: (_) => EventRegistrationSheet(event: event),
    );
  }

  @override
  ConsumerState<EventRegistrationSheet> createState() =>
      _EventRegistrationSheetState();
}

class _EventRegistrationSheetState
    extends ConsumerState<EventRegistrationSheet> {
  bool _acceptedAttendance = true;
  bool _isSubmitting = false;
  EventModel? _confirmedEvent;

  Future<void> _confirmRegistration() async {
    if (!_acceptedAttendance || _isSubmitting) return;
    setState(() => _isSubmitting = true);

    await Future<void>.delayed(const Duration(milliseconds: 450));
    if (!mounted) return;

    final updated = ref
        .read(eventsProvider.notifier)
        .registerForEvent(widget.event.id);
    if (updated != null) {
      ref
          .read(notificationsProvider.notifier)
          .addRegistrationNotification(updated);
    }

    setState(() {
      _isSubmitting = false;
      _confirmedEvent = updated;
    });
  }

  @override
  Widget build(BuildContext context) {
    final member = ref.watch(memberProfileProvider);
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        AppSpacing.xl,
        AppSpacing.md,
        AppSpacing.xl,
        AppSpacing.xl + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: _confirmedEvent != null
          ? _SuccessConfirmationView(
              event: _confirmedEvent!,
              onOpenQrTicket: () {
                final id = _confirmedEvent!.id;
                Navigator.of(context).pop();
                context.push('/events/$id/qr-ticket');
              },
              onClose: () => Navigator.of(context).pop(),
            )
          : Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Handle bar
                Center(
                  child: Container(
                    width: 44,
                    height: 4,
                    decoration: const BoxDecoration(
                      color: AppColors.gray300,
                      borderRadius: AppRadii.pill,
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),

                Row(
                  children: [
                    Container(
                      width: 42,
                      height: 42,
                      decoration: const BoxDecoration(
                        color: AppColors.electric100,
                        borderRadius: AppRadii.button,
                      ),
                      child: const Icon(
                        Icons.bolt_rounded,
                        color: AppColors.electric600,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Tek Tıkla Kayıt Onayı',
                            style: textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: AppColors.navy900,
                            ),
                          ),
                          Text(
                            'Üye bilgilerin otomatik olarak dolduruldu',
                            style: textTheme.bodySmall?.copyWith(
                              color: AppColors.gray600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(
                        Icons.close_rounded,
                        color: AppColors.gray400,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),

                // Etkinlik özet kutusu
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  decoration: BoxDecoration(
                    color: AppColors.navy50,
                    borderRadius: AppRadii.card,
                    border: Border.all(color: AppColors.navy100),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AppStatusBadge(
                        label: widget.event.category,
                        tone: AppBadgeTone.turquoise,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        widget.event.title,
                        style: textTheme.titleMedium?.copyWith(
                          color: AppColors.navy900,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Row(
                        children: [
                          const Icon(
                            Icons.calendar_today_rounded,
                            size: 14,
                            color: AppColors.gray600,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            '${widget.event.dateLabel} • ${widget.event.timeLabel}',
                            style: textTheme.bodySmall?.copyWith(
                              color: AppColors.gray600,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(
                            Icons.location_on_outlined,
                            size: 14,
                            color: AppColors.gray600,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              widget.event.location,
                              style: textTheme.bodySmall?.copyWith(
                                color: AppColors.gray600,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.md),

                // Katılımcı üye bilgileri özeti
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(AppSpacing.md),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: AppRadii.card,
                    border: Border.all(color: AppColors.gray200),
                  ),
                  child: Column(
                    children: [
                      _InfoLine(label: 'Katılımcı', value: member.fullName),
                      const Divider(height: 16),
                      _InfoLine(
                        label: 'Bölüm',
                        value: '${member.department} (${member.gradeLabel})',
                      ),
                      const Divider(height: 16),
                      _InfoLine(label: 'Öğrenci No', value: member.studentNumber),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.md),

                // Katılım onay kutusu
                InkWell(
                  onTap: () =>
                      setState(() => _acceptedAttendance = !_acceptedAttendance),
                  borderRadius: AppRadii.button,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          width: 24,
                          height: 24,
                          child: Checkbox(
                            value: _acceptedAttendance,
                            activeColor: AppColors.electric600,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(6),
                            ),
                            onChanged: (v) => setState(
                              () => _acceptedAttendance = v ?? false,
                            ),
                          ),
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Text(
                            'Etkinlik katılım kurallarını okudum; kapıda giriş için kişisel QR biletimin oluşturulmasını onaylıyorum.',
                            style: textTheme.bodySmall?.copyWith(
                              color: AppColors.gray600,
                              height: 1.4,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),

                AppButton(
                  label: 'Kaydı Onayla ve QR Bilet Oluştur',
                  icon: Icons.check_circle_outline_rounded,
                  isLoading: _isSubmitting,
                  onPressed: _acceptedAttendance ? _confirmRegistration : null,
                ),
                const SizedBox(height: AppSpacing.sm),
                AppButton(
                  label: 'Vazgeç',
                  variant: AppButtonVariant.ghost,
                  compact: true,
                  onPressed: _isSubmitting
                      ? null
                      : () => Navigator.of(context).pop(),
                ),
              ],
            ),
    );
  }
}

class _InfoLine extends StatelessWidget {
  const _InfoLine({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Row(
      children: [
        Text(
          label,
          style: textTheme.bodySmall?.copyWith(color: AppColors.gray400),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: textTheme.labelMedium?.copyWith(
              color: AppColors.navy900,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}

class _SuccessConfirmationView extends StatelessWidget {
  const _SuccessConfirmationView({
    required this.event,
    required this.onOpenQrTicket,
    required this.onClose,
  });

  final EventModel event;
  final VoidCallback onOpenQrTicket;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 44,
          height: 4,
          decoration: const BoxDecoration(
            color: AppColors.gray300,
            borderRadius: AppRadii.pill,
          ),
        ),
        const SizedBox(height: AppSpacing.xl),
        Container(
          width: 68,
          height: 68,
          decoration: const BoxDecoration(
            color: AppColors.successSurface,
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.verified_rounded,
            size: 38,
            color: AppColors.success,
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        Text(
          'Kaydın Başarıyla Tamamlandı!',
          textAlign: TextAlign.center,
          style: textTheme.headlineMedium?.copyWith(
            fontWeight: FontWeight.w700,
            color: AppColors.navy900,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        Text(
          '${event.title} için kriptografik QR biletin hazırlandı. Etkinlik girişinde görevlilere okutarak hızlıca giriş yapabilirsin.',
          textAlign: TextAlign.center,
          style: textTheme.bodyMedium?.copyWith(color: AppColors.gray600),
        ),
        const SizedBox(height: AppSpacing.xl),
        AppButton(
          label: 'QR Biletimi Görüntüle',
          icon: Icons.qr_code_2_rounded,
          variant: AppButtonVariant.secondary,
          onPressed: onOpenQrTicket,
        ),
        const SizedBox(height: AppSpacing.sm),
        AppButton(
          label: 'Etkinlik Sayfasına Dön',
          variant: AppButtonVariant.outlined,
          compact: true,
          onPressed: onClose,
        ),
      ],
    );
  }
}
