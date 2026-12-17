import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/models/event_dto.dart';
import '../../../../shared/models/event_registration_dto.dart';
import '../../data/events_repository_impl.dart';

/// Tüm etkinlikleri sağlayan provider.
final eventsListProvider = FutureProvider<List<EventDto>>((ref) {
  return ref.watch(eventsRepositoryProvider).getEvents();
});

/// Seçili etkinliğin detayını sağlayan family provider.
final eventDetailProvider = FutureProvider.family<EventDto, String>((ref, id) {
  return ref.watch(eventsRepositoryProvider).getEventDetail(id);
});

/// Giriş yapmış üyenin etkinlik kayıtlarını ve QR biletlerini sağlayan provider.
final myRegistrationsProvider =
    FutureProvider<List<EventRegistrationDto>>((ref) {
  return ref.watch(eventsRepositoryProvider).getMyRegistrations();
});

/// Tek tıkla etkinlik kaydı işlemini yöneten controller.
class EventRegistrationController extends AsyncNotifier<EventRegistrationDto?> {
  @override
  Future<EventRegistrationDto?> build() async => null;

  Future<EventRegistrationDto?> register(String eventId) async {
    state = const AsyncLoading();
    final result = await AsyncValue.guard(() async {
      final registration =
          await ref.read(eventsRepositoryProvider).registerForEvent(eventId);
      ref.invalidate(myRegistrationsProvider);
      ref.invalidate(eventsListProvider);
      ref.invalidate(eventDetailProvider(eventId));
      return registration;
    });
    state = result;
    return result.value;
  }
}

final eventRegistrationControllerProvider =
    AsyncNotifierProvider<EventRegistrationController, EventRegistrationDto?>(
  EventRegistrationController.new,
);
