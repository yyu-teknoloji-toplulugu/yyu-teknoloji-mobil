import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/data/icon_helper.dart';
import '../../../../shared/data/mock_app_state.dart';
import '../../../../shared/models/app_models.dart';
import '../../../../shared/widgets/app_status_badge.dart';
import '../../../../shared/widgets/brand_wordmark.dart';

/// Modül 2: Etkinlik girişinde okutulmaya uygun yüksek kontrastlı Kayıt QR Bilet Ekranı.
class EventQrTicketScreen extends ConsumerWidget {
  const EventQrTicketScreen({
    super.key,
    required this.eventId,
  });

  final String eventId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final events = ref.watch(eventsProvider);
    final member = ref.watch(memberProfileProvider);
    final event = events
        .where((e) => e.id == eventId)
        .cast<EventModel?>()
        .firstOrNull;

    if (event == null || !event.hasTicket) {
      return Scaffold(
        appBar: AppBar(title: const Text('Kayıt QR Bileti')),
        body: const Center(
          child: Text('Bu etkinlik için aktif bir QR bilet bulunamadı.'),
        ),
      );
    }

    final isAttended = event.status == EventRegistrationStatus.attended;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: AppColors.navy950,
      appBar: AppBar(
        backgroundColor: AppColors.navy950,
        foregroundColor: AppColors.white,
        shape: const Border(),
        title: Text(
          'Etkinlik QR Bileti',
          style: textTheme.titleLarge?.copyWith(color: AppColors.white),
        ),
        actions: [
          IconButton(
            tooltip: 'Etkinlik Detayı',
            onPressed: () => context.push('/events/${event.id}'),
            icon: const Icon(Icons.info_outline_rounded, color: AppColors.white),
          ),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.brandHeroGradient),
        child: SafeArea(
          top: false,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.xl,
              AppSpacing.md,
              AppSpacing.xl,
              AppSpacing.xxl,
            ),
            children: [
              // Üst yönlendirme notu
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: AppColors.white.withValues(alpha: 0.08),
                  borderRadius: AppRadii.button,
                  border: Border.all(
                    color: AppColors.white.withValues(alpha: 0.14),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      isAttended
                          ? Icons.verified_user_rounded
                          : Icons.qr_code_scanner_rounded,
                      size: 18,
                      color: isAttended
                          ? AppColors.turquoise400
                          : AppColors.electric500,
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: Text(
                        isAttended
                            ? 'Giriş doğrulaman tamamlandı. Katılım kaydın profiline işlendi.'
                            : 'Etkinlik kapısında ekran parlaklığını artırarak QR kodu görevliye okut.',
                        style: textTheme.bodySmall?.copyWith(
                          color: AppColors.electric100,
                          height: 1.35,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),

              // Yüksek Kontrastlı Beyaz Bilet Kartı
              Container(
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: AppRadii.modal,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.28),
                      blurRadius: 28,
                      offset: const Offset(0, 12),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Üst Gradient Marka Çizgisi
                    Container(
                      height: 6,
                      decoration: const BoxDecoration(
                        gradient: AppColors.brandAccentGradient,
                        borderRadius: BorderRadius.vertical(
                          top: Radius.circular(AppRadii.xxl),
                        ),
                      ),
                    ),

                    // Bilet Üst Bilgi Bölümü
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.xl,
                        AppSpacing.lg,
                        AppSpacing.xl,
                        AppSpacing.lg,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Expanded(
                                child: BrandWordmark(
                                  variant: BrandWordmarkVariant.compactLight,
                                ),
                              ),
                              AppStatusBadge(
                                label: isAttended ? 'Katıldı' : 'Kayıtlı',
                                tone: isAttended
                                    ? AppBadgeTone.success
                                    : AppBadgeTone.electric,
                                icon: isAttended
                                    ? Icons.check_circle_rounded
                                    : Icons.confirmation_number_rounded,
                                solid: true,
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          Text(
                            event.title,
                            style: textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w800,
                              color: AppColors.navy900,
                              height: 1.25,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.md),

                          // Tarih/Saat & Konum Grid
                          Container(
                            padding: const EdgeInsets.all(AppSpacing.md),
                            decoration: BoxDecoration(
                              color: AppColors.gray50,
                              borderRadius: AppRadii.button,
                              border: Border.all(color: AppColors.gray200),
                            ),
                            child: Column(
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: _TicketMetaField(
                                        label: 'TARİH',
                                        value: event.dateLabel,
                                      ),
                                    ),
                                    const SizedBox(width: AppSpacing.md),
                                    Expanded(
                                      child: _TicketMetaField(
                                        label: 'SAAT',
                                        value: event.timeLabel,
                                      ),
                                    ),
                                  ],
                                ),
                                const Divider(height: 18),
                                Row(
                                  children: [
                                    Expanded(
                                      child: _TicketMetaField(
                                        label: 'KONUM',
                                        value: event.location,
                                      ),
                                    ),
                                  ],
                                ),
                                const Divider(height: 18),
                                Row(
                                  children: [
                                    Expanded(
                                      child: _TicketMetaField(
                                        label: 'KATILIMCI',
                                        value: member.fullName,
                                      ),
                                    ),
                                    const SizedBox(width: AppSpacing.md),
                                    Expanded(
                                      child: _TicketMetaField(
                                        label: 'ÖĞRENCİ NO',
                                        value: member.studentNumber,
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

                    // Perfore Bilet Kesik Çizgi Ayırıcısı
                    const _TicketPerforationDivider(),

                    // Yüksek Kontrastlı QR Kod Alanı
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.xl,
                        AppSpacing.lg,
                        AppSpacing.xl,
                        AppSpacing.xl,
                      ),
                      child: Column(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(18),
                            decoration: BoxDecoration(
                              color: AppColors.white,
                              borderRadius: AppRadii.heroCard,
                              border: Border.all(
                                color: isAttended
                                    ? AppColors.success
                                    : AppColors.navy900,
                                width: 2,
                              ),
                            ),
                            child: QrImageView(
                              data: event.qrToken!,
                              version: QrVersions.auto,
                              size: 212,
                              backgroundColor: AppColors.white,
                              eyeStyle: const QrEyeStyle(
                                eyeShape: QrEyeShape.square,
                                color: Colors.black,
                              ),
                              dataModuleStyle: const QrDataModuleStyle(
                                dataModuleShape: QrDataModuleShape.square,
                                color: Colors.black,
                              ),
                              errorCorrectionLevel: QrErrorCorrectLevel.H,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.md),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 7,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.navy50,
                              borderRadius: AppRadii.pill,
                              border: Border.all(color: AppColors.navy100),
                            ),
                            child: Text(
                              'BİLET KODU: ${formatMaskedVerificationCode(event.qrToken!)}',
                              style: textTheme.labelMedium?.copyWith(
                                letterSpacing: 1.1,
                                fontWeight: FontWeight.w700,
                                color: AppColors.navy900,
                              ),
                            ),
                          ),
                          const SizedBox(height: AppSpacing.sm),
                          Text(
                            'Kriptografik tek kullanımlık check-in belirteci',
                            textAlign: TextAlign.center,
                            style: textTheme.bodySmall?.copyWith(
                              color: AppColors.gray400,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: AppSpacing.lg),

              // Demo Check-in Durum Değiştirme Butonu (Kayıtlı <-> Katıldı)
              OutlinedButton.icon(
                onPressed: () {
                  ref
                      .read(eventsProvider.notifier)
                      .toggleDemoCheckInStatus(event.id);
                },
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.white,
                  backgroundColor: AppColors.white.withValues(alpha: 0.08),
                  side: BorderSide(
                    color: AppColors.turquoise400.withValues(alpha: 0.45),
                  ),
                  minimumSize: const Size.fromHeight(48),
                  shape: const RoundedRectangleBorder(
                    borderRadius: AppRadii.button,
                  ),
                ),
                icon: Icon(
                  isAttended
                      ? Icons.replay_rounded
                      : Icons.qr_code_scanner_rounded,
                  size: 19,
                  color: AppColors.turquoise400,
                ),
                label: Text(
                  isAttended
                      ? 'Demo: Durumu "Kayıtlı" Olarak Geri Al'
                      : 'Demo: Kapıda QR Okutmasını Simüle Et ("Katıldı")',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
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

class _TicketMetaField extends StatelessWidget {
  const _TicketMetaField({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: textTheme.labelSmall?.copyWith(
            fontSize: 10,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.9,
            color: AppColors.gray400,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: textTheme.labelLarge?.copyWith(
            fontSize: 13.5,
            fontWeight: FontWeight.w700,
            color: AppColors.navy900,
          ),
        ),
      ],
    );
  }
}

class _TicketPerforationDivider extends StatelessWidget {
  const _TicketPerforationDivider();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 24,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final dashCount = (constraints.maxWidth / 12).floor();
                return Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: List.generate(
                    dashCount,
                    (_) => Container(
                      width: 6,
                      height: 1.5,
                      color: AppColors.gray200,
                    ),
                  ),
                );
              },
            ),
          ),
          Positioned(
            left: -12,
            child: Container(
              width: 24,
              height: 24,
              decoration: const BoxDecoration(
                color: AppColors.navy900,
                shape: BoxShape.circle,
              ),
            ),
          ),
          Positioned(
            right: -12,
            child: Container(
              width: 24,
              height: 24,
              decoration: const BoxDecoration(
                color: AppColors.navy900,
                shape: BoxShape.circle,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
