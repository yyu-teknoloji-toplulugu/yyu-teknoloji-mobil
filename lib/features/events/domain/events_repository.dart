import '../../../shared/models/event_dto.dart';
import '../../../shared/models/event_registration_dto.dart';

/// Etkinlik kayıt ve bilet durumu (`Kayıtlı`, `Katıldı`, `İptal`).
enum EventRegistrationStatus {
  registered('Kayıtlı'),
  attended('Katıldı'),
  cancelled('İptal');

  const EventRegistrationStatus(this.label);

  final String label;

  static EventRegistrationStatus fromApi(String? raw) {
    return switch (raw?.trim().toUpperCase()) {
      'ATTENDED' => EventRegistrationStatus.attended,
      'CANCELLED' || 'CANCELED' => EventRegistrationStatus.cancelled,
      _ => EventRegistrationStatus.registered,
    };
  }
}

/// Etkinlikler ve QR Bilet veri sözleşmesi.
abstract interface class EventsRepository {
  Future<List<EventDto>> getEvents();

  Future<EventDto> getEventDetail(String eventId);

  Future<List<EventRegistrationDto>> getMyRegistrations();

  Future<EventRegistrationDto> registerForEvent(String eventId);
}
