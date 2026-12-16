// ============================================================================
// DOSYA: lib/features/events/presentation/screens/event_qr_ticket_screen.dart
// GÖREV: Issue #9 — Tam Ekran Kriptografik Etkinlik Kayıt QR Bileti
// ============================================================================
//
// GÜVENLİK KURALI (`.antigravityrules` Bölüm 2):
// Etkinlik QR biletinin içine yalnızca sunucunun ürettiği tahmin edilemez
// kriptografik `qr_token` değeri yazılır. Sıralı `event_id` veya `user_id`
// ASLA QR içine konulmaz!

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/widgets/error_view.dart';
import '../../../../shared/widgets/loading_view.dart';
import '../../../profile/domain/member_profile.dart';
import '../../../profile/presentation/widgets/qr_code_view.dart';
import '../providers/events_controller.dart';

class EventQrTicketScreen extends ConsumerWidget {
  const EventQrTicketScreen({super.key, required this.eventId});

  final String eventId;

  static const Color _navy950 = Color(0xFF071426);
  static const Color _navy900 = Color(0xFF0B1F3A);
  static const Color _navy800 = Color(0xFF132E54);
  static const Color _electric600 = Color(0xFF1D5EFF);
  static const Color _turquoise400 = Color(0xFF22D3E6);
  static const Color _gray50 = Color(0xFFF6F8FB);
  static const Color _gray200 = Color(0xFFDCE3EE);
  static const Color _gray600 = Color(0xFF4E5D75);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final eventsAsync = ref.watch(eventsControllerProvider);

    return Scaffold(
      backgroundColor: _navy950,
      appBar: AppBar(
        backgroundColor: _navy950,
        foregroundColor: Colors.white,
        systemOverlayStyle: SystemUiOverlayStyle.light,
        elevation: 0,
        title: const Text(
          'Etkinlik QR Biletim',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700),
        ),
      ),
      body: eventsAsync.when(
        loading: () => const LoadingView(message: 'Bilet hazırlanıyor...'),
        error: (error, _) => ErrorView(
          message: error.toString(),
          onRetry: () => ref.read(eventsControllerProvider.notifier).refresh(),
        ),
        data: (_) {
          final item = ref
              .read(eventsControllerProvider.notifier)
              .findById(eventId);
          if (item == null || item.registration == null) {
            return ErrorView(
              message: 'Bu etkinlik için aktif bir kayıt bileti bulunamadı.',
              onRetry: () =>
                  ref.read(eventsControllerProvider.notifier).refresh(),
            );
          }

          final event = item.event;
          final token = item.ticketQrToken;

          return DecoratedBox(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [_navy950, _navy900, _navy800],
              ),
            ),
            child: SafeArea(
              top: false,
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 400),
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(24),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Üst Koyu Bilet Başlığı
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(20),
                            decoration: const BoxDecoration(
                              borderRadius: BorderRadius.vertical(
                                top: Radius.circular(24),
                              ),
                              gradient: LinearGradient(
                                colors: [_navy900, _navy800],
                              ),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: _electric600,
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                  child: Text(
                                    item.isAttended
                                        ? 'GİRİŞ ONAYLANDI'
                                        : 'KAYITLI BİLET',
                                    style: const TextStyle(
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  event.title,
                                  style: const TextStyle(
                                    fontSize: 19,
                                    fontWeight: FontWeight.w800,
                                    color: Colors.white,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  event.location ?? 'YYÜ Kampüs',
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: _turquoise400,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),

                          // Yüksek Kontrastlı QR Alanı
                          Padding(
                            padding: const EdgeInsets.all(24),
                            child: Column(
                              children: [
                                Container(
                                  key: const Key('event_qr_ticket_box'),
                                  padding: const EdgeInsets.all(16),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(
                                      color: _navy900,
                                      width: 2,
                                    ),
                                  ),
                                  child: SecureQrCodeView(
                                    qrToken: token,
                                    size: 216,
                                  ),
                                ),
                                const SizedBox(height: 20),
                                Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.all(AppSpacing.md),
                                  decoration: BoxDecoration(
                                    color: _gray50,
                                    borderRadius: BorderRadius.circular(
                                      AppSpacing.radiusMd,
                                    ),
                                    border: Border.all(color: _gray200),
                                  ),
                                  child: Wrap(
                                    alignment: WrapAlignment.spaceBetween,
                                    crossAxisAlignment:
                                        WrapCrossAlignment.center,
                                    spacing: 8,
                                    runSpacing: 4,
                                    children: [
                                      const Text(
                                        'DOĞRULAMA KODU',
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w700,
                                          color: _gray600,
                                        ),
                                      ),
                                      Text(
                                        QrTokenSecurity.formatMaskedCode(token),
                                        style: const TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w800,
                                          color: _navy900,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 12),
                                const Text(
                                  'Etkinlik kapısında görevliye bu QR biletini okutarak giriş yapabilirsiniz.',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    color: _gray600,
                                    height: 1.4,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
