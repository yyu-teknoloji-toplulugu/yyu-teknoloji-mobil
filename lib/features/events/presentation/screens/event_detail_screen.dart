import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/models/event_dto.dart';
import '../../../../shared/models/event_registration_dto.dart';
import '../../../../shared/widgets/error_view.dart';
import '../../../../shared/widgets/loading_view.dart';
import '../../domain/events_repository.dart';
import '../providers/events_controller.dart';
import '../widgets/registration_status_badge.dart';
import 'event_qr_ticket_screen.dart';

/// Etkinlik detay, tek tıkla kayıt ve QR bilet erişim ekranı.
class EventDetailScreen extends ConsumerWidget {
  const EventDetailScreen({
    super.key,
    required this.eventId,
  });

  final String eventId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final eventAsync = ref.watch(eventDetailProvider(eventId));
    final registrationsAsync = ref.watch(myRegistrationsProvider);
    final regActionState = ref.watch(eventRegistrationControllerProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Etkinlik Detayı'),
      ),
      body: eventAsync.when(
        loading: () => const LoadingView(message: 'Etkinlik yükleniyor...'),
        error: (err, _) => ErrorView(
          message: err.toString(),
          onRetry: () => ref.invalidate(eventDetailProvider(eventId)),
        ),
        data: (event) {
          final existingReg = _findActiveRegistration(
            registrationsAsync.value,
            event.id,
          );

          return RefreshIndicator(
            onRefresh: () async {
              ref.invalidate(eventDetailProvider(eventId));
              ref.invalidate(myRegistrationsProvider);
              await ref.read(eventDetailProvider(eventId).future);
            },
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(AppSpacing.md),
              children: [
                _buildHeaderCard(context, event),
                const SizedBox(height: AppSpacing.md),
                _buildInfoCard(context, event),
                const SizedBox(height: AppSpacing.md),
                _buildDescriptionCard(context, event),
                const SizedBox(height: AppSpacing.lg),
                _buildActionSection(
                  context: context,
                  ref: ref,
                  event: event,
                  existingRegistration: existingReg,
                  isSubmitting: regActionState.isLoading,
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  EventRegistrationDto? _findActiveRegistration(
    List<EventRegistrationDto>? registrations,
    String targetEventId,
  ) {
    if (registrations == null) return null;
    for (final reg in registrations) {
      final regEventId = reg.eventId ?? reg.event?.id;
      if (regEventId == targetEventId &&
          EventRegistrationStatus.fromApi(reg.status) !=
              EventRegistrationStatus.cancelled) {
        return reg;
      }
    }
    return null;
  }

  Widget _buildHeaderCard(BuildContext context, EventDto event) {
    final theme = Theme.of(context);
    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (event.committee != null)
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.sm + 2,
                  vertical: AppSpacing.xs,
                ),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  event.committee!.name,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              event.title,
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            if (event.summary != null && event.summary!.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.sm),
              Text(
                event.summary!,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildInfoCard(BuildContext context, EventDto event) {
    final registeredCount = event.count?.registrations;
    final capacityText = event.capacity != null
        ? '${registeredCount ?? 0} / ${event.capacity} kişi'
        : (registeredCount != null ? '$registeredCount kişi kayıtlı' : 'Belirtilmedi');

    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          children: [
            _InfoRow(
              icon: Icons.calendar_today_outlined,
              label: 'Tarih',
              value: event.startsAt != null
                  ? _formatDateTime(event.startsAt!.toLocal())
                  : 'Duyurulacak',
            ),
            const Divider(height: AppSpacing.lg),
            _InfoRow(
              icon: Icons.location_on_outlined,
              label: 'Konum',
              value: event.location ?? 'Belirtilmedi',
            ),
            const Divider(height: AppSpacing.lg),
            _InfoRow(
              icon: Icons.groups_outlined,
              label: 'Kontenjan',
              value: capacityText,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDescriptionCard(BuildContext context, EventDto event) {
    final theme = Theme.of(context);
    final body = event.description?.trim().isNotEmpty == true
        ? event.description!
        : (event.summary ?? 'Etkinlik detayları yakında paylaşılacaktır.');

    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Etkinlik Hakkında',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              body,
              style: theme.textTheme.bodyMedium?.copyWith(height: 1.5),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionSection({
    required BuildContext context,
    required WidgetRef ref,
    required EventDto event,
    required EventRegistrationDto? existingRegistration,
    required bool isSubmitting,
  }) {
    if (existingRegistration != null) {
      final status = EventRegistrationStatus.fromApi(existingRegistration.status);
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text('Kayıt Durumu: '),
              RegistrationStatusBadge(status: status),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          FilledButton.icon(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => EventQrTicketScreen(
                    registration: existingRegistration,
                  ),
                ),
              );
            },
            icon: const Icon(Icons.qr_code_2_rounded),
            label: const Text('QR Biletimi Göster'),
          ),
        ],
      );
    }

    return FilledButton.icon(
      onPressed: isSubmitting
          ? null
          : () async {
              final registration = await ref
                  .read(eventRegistrationControllerProvider.notifier)
                  .register(event.id);
              if (!context.mounted) return;
              if (registration != null) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Etkinliğe kaydınız oluşturuldu!'),
                  ),
                );
              } else {
                final err = ref.read(eventRegistrationControllerProvider).error;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      err?.toString() ?? 'Kayıt sırasında bir hata oluştu.',
                    ),
                  ),
                );
              }
            },
      icon: isSubmitting
          ? const SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : const Icon(Icons.check_circle_outline_rounded),
      label: Text(isSubmitting ? 'Kaydediliyor...' : 'Tek Tıkla Kayıt Ol'),
    );
  }

  String _formatDateTime(DateTime dt) {
    final day = dt.day.toString().padLeft(2, '0');
    final month = dt.month.toString().padLeft(2, '0');
    final hour = dt.hour.toString().padLeft(2, '0');
    final minute = dt.minute.toString().padLeft(2, '0');
    return '$day.$month.${dt.year} • $hour:$minute';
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
    final theme = Theme.of(context);
    return Row(
      children: [
        Icon(icon, size: 20, color: AppColors.primary),
        const SizedBox(width: AppSpacing.sm + 4),
        Text(
          label,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const Spacer(),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}
