import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/models/event_dto.dart';
import '../../../../shared/models/event_registration_dto.dart';
import '../../../../shared/widgets/empty_view.dart';
import '../../../../shared/widgets/error_view.dart';
import '../../../../shared/widgets/loading_view.dart';
import '../../domain/events_repository.dart';
import '../providers/events_controller.dart';
import '../widgets/registration_status_badge.dart';
import 'event_qr_ticket_screen.dart';

/// Etkinlikler ve Biletlerim (QR) sekmelerini barındıran ana etkinlik ekranı.
class EventsScreen extends ConsumerWidget {
  const EventsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Etkinlikler'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Tüm Etkinlikler'),
              Tab(text: 'Biletlerim (QR)'),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            _EventsListTab(),
            _MyTicketsTab(),
          ],
        ),
      ),
    );
  }
}

class _EventsListTab extends ConsumerWidget {
  const _EventsListTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final eventsAsync = ref.watch(eventsListProvider);

    return eventsAsync.when(
      loading: () => const LoadingView(message: 'Etkinlikler yükleniyor...'),
      error: (err, _) => ErrorView(
        message: err.toString(),
        onRetry: () => ref.invalidate(eventsListProvider),
      ),
      data: (events) {
        if (events.isEmpty) {
          return RefreshIndicator(
            onRefresh: () async {
              ref.invalidate(eventsListProvider);
              await ref.read(eventsListProvider.future);
            },
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: const [
                SizedBox(height: 120),
                EmptyView(
                  message: 'Henüz planlanmış bir etkinlik bulunmuyor.',
                  icon: Icons.event_busy_outlined,
                ),
              ],
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(eventsListProvider);
            await ref.read(eventsListProvider.future);
          },
          child: ListView.separated(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(AppSpacing.md),
            itemCount: events.length,
            separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm + 4),
            itemBuilder: (context, index) {
              return _EventListCard(event: events[index]);
            },
          ),
        );
      },
    );
  }
}

class _EventListCard extends StatelessWidget {
  const _EventListCard({required this.event});

  final EventDto event;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        onTap: () => context.push('/events/${event.id}'),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (event.committee != null)
                Text(
                  event.committee!.name,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              const SizedBox(height: AppSpacing.xs),
              Text(
                event.title,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (event.summary != null && event.summary!.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.xs),
                Text(
                  event.summary!,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
              const SizedBox(height: AppSpacing.sm + 4),
              Row(
                children: [
                  Icon(
                    Icons.calendar_today_outlined,
                    size: 14,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    event.startsAt != null
                        ? _formatShortDate(event.startsAt!.toLocal())
                        : 'Duyurulacak',
                    style: theme.textTheme.bodySmall,
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Icon(
                    Icons.location_on_outlined,
                    size: 14,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      event.location ?? 'Kampüs',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatShortDate(DateTime dt) {
    final day = dt.day.toString().padLeft(2, '0');
    final month = dt.month.toString().padLeft(2, '0');
    return '$day.$month.${dt.year}';
  }
}

class _MyTicketsTab extends ConsumerWidget {
  const _MyTicketsTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final registrationsAsync = ref.watch(myRegistrationsProvider);

    return registrationsAsync.when(
      loading: () => const LoadingView(message: 'Biletleriniz yükleniyor...'),
      error: (err, _) => ErrorView(
        message: err.toString(),
        onRetry: () => ref.invalidate(myRegistrationsProvider),
      ),
      data: (registrations) {
        if (registrations.isEmpty) {
          return RefreshIndicator(
            onRefresh: () async {
              ref.invalidate(myRegistrationsProvider);
              await ref.read(myRegistrationsProvider.future);
            },
            child: ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: const [
                SizedBox(height: 120),
                EmptyView(
                  message: 'Henüz kayıtlı olduğunuz bir etkinlik bileti yok.',
                  icon: Icons.confirmation_number_outlined,
                ),
              ],
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(myRegistrationsProvider);
            await ref.read(myRegistrationsProvider.future);
          },
          child: ListView.separated(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(AppSpacing.md),
            itemCount: registrations.length,
            separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm + 4),
            itemBuilder: (context, index) {
              return _RegistrationTicketCard(
                registration: registrations[index],
              );
            },
          ),
        );
      },
    );
  }
}

class _RegistrationTicketCard extends StatelessWidget {
  const _RegistrationTicketCard({required this.registration});

  final EventRegistrationDto registration;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final status = EventRegistrationStatus.fromApi(registration.status);

    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    registration.event?.title ?? 'Etkinlik Bileti',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                RegistrationStatusBadge(status: status),
              ],
            ),
            if (registration.event?.location != null) ...[
              const SizedBox(height: AppSpacing.xs),
              Text(
                registration.event!.location!,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
            const SizedBox(height: AppSpacing.md),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) =>
                          EventQrTicketScreen(registration: registration),
                    ),
                  );
                },
                icon: const Icon(Icons.qr_code_2_rounded),
                label: const Text('QR Bileti Aç'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
