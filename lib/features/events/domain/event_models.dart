// ============================================================================
// DOSYA: lib/features/events/domain/event_models.dart
// GÖREV: Issue #9 — Etkinlik, Kayıt Durumu ve QR Bilet Domain Modelleri
// ============================================================================

import '../../../shared/models/event_dto.dart';
import '../../../shared/models/event_registration_dto.dart';

/// Bir etkinliği kullanıcının kendi kayıt/bilet bilgisiyle birleştiren görünüm modeli.
class EventWithRegistration {
  const EventWithRegistration({required this.event, this.registration});

  final EventDto event;
  final EventRegistrationDto? registration;

  bool get isRegistered => registration != null;
  bool get isAttended =>
      registration?.status.trim().toUpperCase() == 'ATTENDED';

  /// Kapasite dolu mu?
  bool get isFull {
    final cap = event.capacity;
    final count = event.count?.registrations;
    if (cap == null || count == null) return false;
    return count >= cap;
  }

  /// QR bilet içinde gösterilecek sunucu üretimi kriptografik token.
  /// (Sıralı `event.id` veya `user_id` ASLA kullanılmaz!)
  String get ticketQrToken => registration?.qrToken ?? '';
}

/// Etkinlik listesi filtre seçenekleri.
enum EventsFilter {
  all('Tümü'),
  registered('Kayıtlı Olduklarım');

  const EventsFilter(this.label);
  final String label;
}
