// ============================================================================
// DOSYA: lib/features/events/presentation/screens/events_screen.dart
// GÖREV: Issue #9 — Etkinlikler Listesi ve Filtreleme Ekranı
// ============================================================================

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/widgets/empty_view.dart';
import '../../../../shared/widgets/error_view.dart';
import '../../../../shared/widgets/loading_view.dart';
import '../../domain/event_models.dart';
import '../providers/events_controller.dart';

class EventsScreen extends ConsumerStatefulWidget {
  const EventsScreen({super.key});

  @override
  ConsumerState<EventsScreen> createState() => _EventsScreenState();
}

class _EventsScreenState extends ConsumerState<EventsScreen> {
  final _searchController = TextEditingController();
  EventsFilter _selectedFilter = EventsFilter.all;
  String _query = '';

  static const Color _navy900 = Color(0xFF0B1F3A);
  static const Color _electric600 = Color(0xFF1D5EFF);
  static const Color _electric100 = Color(0xFFE8F0FF);
  static const Color _successDark = Color(0xFF0B7A5C);
  static const Color _successSurface = Color(0xFFE7F8F2);
  static const Color _gray50 = Color(0xFFF6F8FB);
  static const Color _gray200 = Color(0xFFDCE3EE);
  static const Color _gray600 = Color(0xFF4E5D75);

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<EventWithRegistration> _applyFilters(List<EventWithRegistration> items) {
    final normalized = _query.trim().toLowerCase();
    return items
        .where((item) {
          if (_selectedFilter == EventsFilter.registered &&
              !item.isRegistered) {
            return false;
          }
          if (normalized.isEmpty) return true;
          final titleMatch = item.event.title.toLowerCase().contains(
            normalized,
          );
          final locationMatch = (item.event.location ?? '')
              .toLowerCase()
              .contains(normalized);
          final committeeMatch = (item.event.committee?.name ?? '')
              .toLowerCase()
              .contains(normalized);
          return titleMatch || locationMatch || committeeMatch;
        })
        .toList(growable: false);
  }

  @override
  Widget build(BuildContext context) {
    final eventsAsync = ref.watch(eventsControllerProvider);

    return Scaffold(
      backgroundColor: _gray50,
      appBar: AppBar(title: const Text('Etkinlikler')),
      body: eventsAsync.when(
        loading: () => const LoadingView(message: 'Etkinlikler yükleniyor...'),
        error: (error, _) => ErrorView(
          message: error.toString(),
          onRetry: () => ref.read(eventsControllerProvider.notifier).refresh(),
        ),
        data: (items) {
          final filtered = _applyFilters(items);

          return RefreshIndicator(
            onRefresh: () =>
                ref.read(eventsControllerProvider.notifier).refresh(),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
              children: [
                // Arama Kutusu
                TextField(
                  key: const Key('events_search_field'),
                  controller: _searchController,
                  onChanged: (value) => setState(() => _query = value),
                  decoration: InputDecoration(
                    hintText: 'Etkinlik, konum veya komite ara...',
                    prefixIcon: const Icon(Icons.search_rounded),
                    suffixIcon: _query.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.close_rounded),
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _query = '');
                            },
                          )
                        : null,
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                      borderSide: const BorderSide(color: _gray200),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                      borderSide: const BorderSide(color: _gray200),
                    ),
                  ),
                ),
                const SizedBox(height: 12),

                // Filtre Chip'leri
                Wrap(
                  spacing: 8,
                  children: EventsFilter.values
                      .map((filter) {
                        final selected = _selectedFilter == filter;
                        return ChoiceChip(
                          key: Key('events_filter_${filter.name}'),
                          label: Text(filter.label),
                          selected: selected,
                          selectedColor: _navy900,
                          labelStyle: TextStyle(
                            color: selected ? Colors.white : _gray600,
                            fontWeight: FontWeight.w600,
                          ),
                          onSelected: (_) =>
                              setState(() => _selectedFilter = filter),
                        );
                      })
                      .toList(growable: false),
                ),
                const SizedBox(height: 16),

                if (filtered.isEmpty)
                  const EmptyView(
                    message: 'Aramanıza uygun etkinlik bulunamadı.',
                    icon: Icons.event_busy_outlined,
                  )
                else
                  for (final item in filtered) ...[
                    _EventListCard(
                      item: item,
                      onOpenDetail: () =>
                          context.push('/events/${item.event.id}'),
                      onOpenTicket: item.isRegistered
                          ? () => context.push(
                              '/events/${item.event.id}/qr-ticket',
                            )
                          : null,
                    ),
                    const SizedBox(height: 12),
                  ],
              ],
            ),
          );
        },
      ),
    );
  }
}

class _EventListCard extends StatelessWidget {
  const _EventListCard({
    required this.item,
    required this.onOpenDetail,
    this.onOpenTicket,
  });

  final EventWithRegistration item;
  final VoidCallback onOpenDetail;
  final VoidCallback? onOpenTicket;

  @override
  Widget build(BuildContext context) {
    final event = item.event;
    final radius = BorderRadius.circular(AppSpacing.radiusLg);
    final regCount = event.count?.registrations ?? 0;

    return Material(
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: const BorderSide(color: _EventsScreenState._gray200),
      ),
      child: InkWell(
        key: Key('event_card_${event.id}'),
        onTap: onOpenDetail,
        borderRadius: radius,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  if (event.committee != null)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: _EventsScreenState._electric100,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        event.committee!.name,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: _EventsScreenState._electric600,
                        ),
                      ),
                    ),
                  const Spacer(),
                  if (item.isRegistered)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: item.isAttended
                            ? _EventsScreenState._successSurface
                            : _EventsScreenState._electric100,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        item.isAttended ? 'Katıldı' : 'Kayıtlı',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: item.isAttended
                              ? _EventsScreenState._successDark
                              : _EventsScreenState._electric600,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                event.title,
                style: const TextStyle(
                  fontSize: 16.5,
                  fontWeight: FontWeight.w700,
                  color: _EventsScreenState._navy900,
                ),
              ),
              if (event.summary != null && event.summary!.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(
                  event.summary!,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13.5,
                    color: _EventsScreenState._gray600,
                  ),
                ),
              ],
              const SizedBox(height: 12),
              Row(
                children: [
                  const Icon(
                    Icons.location_on_outlined,
                    size: 16,
                    color: _EventsScreenState._gray600,
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      event.location ?? 'YYÜ Kampüs',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: _EventsScreenState._gray600,
                      ),
                    ),
                  ),
                  if (event.capacity != null)
                    Text(
                      '$regCount/${event.capacity}',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: _EventsScreenState._gray600,
                      ),
                    ),
                ],
              ),
              if (onOpenTicket != null) ...[
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: onOpenTicket,
                    icon: const Icon(Icons.qr_code_2_rounded, size: 18),
                    label: const Text('QR Biletimi Göster'),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
