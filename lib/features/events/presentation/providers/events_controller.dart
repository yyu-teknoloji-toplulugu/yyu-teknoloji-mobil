// ============================================================================
// DOSYA: lib/features/events/presentation/providers/events_controller.dart
// GÖREV: Issue #9 — Etkinlikler ve Tek Tıkla Kayıt Riverpod Durum Yönetimi
// ============================================================================

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/models/event_registration_dto.dart';
import '../../data/events_repository.dart';
import '../../domain/event_models.dart';

class EventsController extends AsyncNotifier<List<EventWithRegistration>> {
  @override
  Future<List<EventWithRegistration>> build() {
    return ref.watch(eventsRepositoryProvider).fetchEvents();
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref.read(eventsRepositoryProvider).fetchEvents(),
    );
  }

  /// Tek tıkla etkinliğe kayıt olur ve yeni oluşan QR bileti state'e işler.
  Future<EventRegistrationDto> register(String eventId) async {
    final registration = await ref
        .read(eventsRepositoryProvider)
        .registerForEvent(eventId);

    final current = state.value;
    if (current != null) {
      state = AsyncData(
        current
            .map(
              (item) => item.event.id == eventId
                  ? EventWithRegistration(
                      event: item.event,
                      registration: registration,
                    )
                  : item,
            )
            .toList(growable: false),
      );
    } else {
      await refresh();
    }
    return registration;
  }

  /// Verilen `eventId` için listedeki güncel etkinlik + bilet bilgisini bulur.
  EventWithRegistration? findById(String eventId) {
    final items = state.value;
    if (items == null) return null;
    for (final item in items) {
      if (item.event.id == eventId) return item;
    }
    return null;
  }
}

final eventsControllerProvider =
    AsyncNotifierProvider<EventsController, List<EventWithRegistration>>(
      EventsController.new,
    );
