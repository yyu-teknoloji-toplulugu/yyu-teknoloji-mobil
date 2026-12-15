import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/data/mock_app_state.dart';
import '../../../../shared/widgets/app_empty_state.dart';
import '../../../../shared/widgets/notification_icon_button.dart';
import '../widgets/event_card.dart';

/// Etkinlikler sekmesi: kategori ve kayıt durumuna göre filtrelenebilir etkinlik listesi.
class EventsScreen extends ConsumerStatefulWidget {
  const EventsScreen({super.key});

  @override
  ConsumerState<EventsScreen> createState() => _EventsScreenState();
}

class _EventsScreenState extends ConsumerState<EventsScreen> {
  static const List<String> _filters = [
    'Tümü',
    'Kayıtlarım',
    'Hackathon',
    'Eğitim',
    'Siber Güvenlik',
    'Söyleşi',
    'Geçmiş',
  ];

  String _selectedFilter = 'Tümü';

  @override
  Widget build(BuildContext context) {
    final allEvents = ref.watch(eventsProvider);

    final filtered = allEvents.where((event) {
      return switch (_selectedFilter) {
        'Tümü' => !event.isPast,
        'Kayıtlarım' => event.hasTicket,
        'Geçmiş' => event.isPast,
        _ => event.category == _selectedFilter,
      };
    }).toList();

    return Scaffold(
      appBar: AppBar(
        titleSpacing: AppSpacing.xl,
        title: const Text('Etkinlikler'),
        actions: const [NotificationIconButton()],
      ),
      body: Column(
        children: [
          // Yatay kaydırılabilir filtre çipleri
          Container(
            color: AppColors.white,
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
            child: SizedBox(
              height: 38,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: AppSpacing.pagePadding,
                itemCount: _filters.length,
                separatorBuilder: (_, __) =>
                    const SizedBox(width: AppSpacing.sm),
                itemBuilder: (context, index) {
                  final filter = _filters[index];
                  final isSelected = filter == _selectedFilter;
                  return ChoiceChip(
                    label: Text(filter),
                    selected: isSelected,
                    showCheckmark: false,
                    onSelected: (_) => setState(() => _selectedFilter = filter),
                    backgroundColor: AppColors.white,
                    selectedColor: AppColors.navy900,
                    side: BorderSide(
                      color: isSelected ? AppColors.navy900 : AppColors.gray200,
                    ),
                    shape: const StadiumBorder(),
                    labelStyle: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: isSelected ? AppColors.white : AppColors.gray600,
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                  );
                },
              ),
            ),
          ),
          const Divider(height: 1),

          Expanded(
            child: filtered.isEmpty
                ? AppEmptyState(
                    icon: Icons.event_busy_rounded,
                    title: 'Bu filtrede etkinlik bulunamadı',
                    description:
                        'Farklı bir kategori seçerek yaklaşan topluluk etkinliklerini inceleyebilirsin.',
                    actionLabel: 'Tüm Etkinlikleri Göster',
                    onAction: () => setState(() => _selectedFilter = 'Tümü'),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.xl,
                      AppSpacing.lg,
                      AppSpacing.xl,
                      AppSpacing.xxxl,
                    ),
                    itemCount: filtered.length,
                    separatorBuilder: (_, __) =>
                        const SizedBox(height: AppSpacing.md),
                    itemBuilder: (context, index) {
                      final event = filtered[index];
                      return EventCard(
                        event: event,
                        onTap: () => context.push('/events/${event.id}'),
                        onQrTap: event.hasTicket
                            ? () =>
                                context.push('/events/${event.id}/qr-ticket')
                            : null,
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
