// ============================================================================
// DOSYA: lib/features/events/presentation/screens/event_detail_screen.dart
// GÖREV: Issue #9 — Etkinlik Detay ve Tek Tıkla Kayıt Ekranı (`/events/:id`)
// ============================================================================

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/widgets/error_view.dart';
import '../../../../shared/widgets/loading_view.dart';
import '../providers/events_controller.dart';

class EventDetailScreen extends ConsumerStatefulWidget {
  const EventDetailScreen({super.key, required this.eventId});

  final String eventId;

  @override
  ConsumerState<EventDetailScreen> createState() => _EventDetailScreenState();
}

class _EventDetailScreenState extends ConsumerState<EventDetailScreen> {
  bool _isSubmitting = false;
  String? _actionError;

  static const Color _navy950 = Color(0xFF071426);
  static const Color _navy900 = Color(0xFF0B1F3A);
  static const Color _navy800 = Color(0xFF132E54);
  static const Color _electric600 = Color(0xFF1D5EFF);
  static const Color _turquoise400 = Color(0xFF22D3E6);
  static const Color _gray50 = Color(0xFFF6F8FB);
  static const Color _gray200 = Color(0xFFDCE3EE);
  static const Color _gray600 = Color(0xFF4E5D75);

  Future<void> _register() async {
    if (_isSubmitting) return;
    setState(() {
      _isSubmitting = true;
      _actionError = null;
    });

    try {
      await ref
          .read(eventsControllerProvider.notifier)
          .register(widget.eventId);
      if (mounted) {
        context.push('/events/${widget.eventId}/qr-ticket');
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _actionError =
              'Etkinliğe kayıt tamamlanamadı. Lütfen tekrar deneyin.';
        });
      }
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final eventsAsync = ref.watch(eventsControllerProvider);

    return Scaffold(
      backgroundColor: _gray50,
      appBar: AppBar(title: const Text('Etkinlik Detayı')),
      body: eventsAsync.when(
        loading: () => const LoadingView(message: 'Etkinlik yükleniyor...'),
        error: (error, _) => ErrorView(
          message: error.toString(),
          onRetry: () => ref.read(eventsControllerProvider.notifier).refresh(),
        ),
        data: (_) {
          final item = ref
              .read(eventsControllerProvider.notifier)
              .findById(widget.eventId);

          if (item == null) {
            return ErrorView(
              message: 'Etkinlik bulunamadı.',
              onRetry: () =>
                  ref.read(eventsControllerProvider.notifier).refresh(),
            );
          }

          final event = item.event;
          final regCount = event.count?.registrations ?? 0;
          final capacityText = event.capacity != null
              ? '$regCount / ${event.capacity} Kontenjan'
              : '$regCount Katılımcı';

          return Column(
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    // Üst Kurumsal Başlık Kartı
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        gradient: const LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [_navy950, _navy900, _navy800],
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (event.committee != null)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: _turquoise400.withValues(alpha: 0.16),
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                event.committee!.name,
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: _turquoise400,
                                ),
                              ),
                            ),
                          const SizedBox(height: 12),
                          Text(
                            event.title,
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                              height: 1.25,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Tarih, Konum ve Kontenjan Bilgisi
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(
                          AppSpacing.radiusLg,
                        ),
                        border: Border.all(color: _gray200),
                      ),
                      child: Column(
                        children: [
                          _InfoRow(
                            icon: Icons.calendar_today_outlined,
                            label: 'Tarih ve Saat',
                            value: _formatDateTime(event.startsAt),
                          ),
                          const Divider(height: 20),
                          _InfoRow(
                            icon: Icons.location_on_outlined,
                            label: 'Konum',
                            value: event.location ?? 'YYÜ Kampüs',
                          ),
                          const Divider(height: 20),
                          _InfoRow(
                            icon: Icons.groups_outlined,
                            label: 'Katılımcı Durumu',
                            value: capacityText,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Etkinlik Açıklaması
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(
                          AppSpacing.radiusLg,
                        ),
                        border: Border.all(color: _gray200),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Etkinlik Hakkında',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: _navy900,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            event.description ??
                                event.summary ??
                                'Etkinlik detayları yakında paylaşılacaktır.',
                            style: const TextStyle(
                              fontSize: 14.5,
                              color: _gray600,
                              height: 1.55,
                            ),
                          ),
                        ],
                      ),
                    ),

                    if (_actionError != null) ...[
                      const SizedBox(height: 12),
                      Text(
                        _actionError!,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 13,
                          color: Color(0xFFDC2626),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ],
                ),
              ),

              // Alt Sabit Aksiyon Çubuğu
              Container(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  border: Border(top: BorderSide(color: _gray200)),
                ),
                child: SafeArea(
                  top: false,
                  child: SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: item.isRegistered
                        ? ElevatedButton.icon(
                            key: const Key('event_open_qr_ticket_button'),
                            onPressed: () =>
                                context.push('/events/${event.id}/qr-ticket'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: _navy900,
                              foregroundColor: Colors.white,
                            ),
                            icon: const Icon(Icons.qr_code_2_rounded),
                            label: const Text('QR Biletimi Göster'),
                          )
                        : ElevatedButton(
                            key: const Key('event_register_button'),
                            onPressed: (_isSubmitting || item.isFull)
                                ? null
                                : _register,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: _electric600,
                              foregroundColor: Colors.white,
                            ),
                            child: _isSubmitting
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2.2,
                                      color: Colors.white,
                                    ),
                                  )
                                : Text(
                                    item.isFull
                                        ? 'Kontenjan Dolu'
                                        : 'Tek Tıkla Kayıt Ol',
                                  ),
                          ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  String _formatDateTime(DateTime? dt) {
    if (dt == null) return 'Tarih yakında duyurulacak';
    final local = dt.toLocal();
    final day = local.day.toString().padLeft(2, '0');
    final month = local.month.toString().padLeft(2, '0');
    final hour = local.hour.toString().padLeft(2, '0');
    final minute = local.minute.toString().padLeft(2, '0');
    return '$day.$month.${local.year} • $hour:$minute';
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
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
        Icon(icon, size: 20, color: _EventDetailScreenState._electric600),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 11.5,
                  color: _EventDetailScreenState._gray600,
                ),
              ),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: _EventDetailScreenState._navy900,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
