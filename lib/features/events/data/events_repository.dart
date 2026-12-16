// ============================================================================
// DOSYA: lib/features/events/data/events_repository.dart
// GÖREV: Issue #9 — Etkinlik Listesi, Detay ve Tek Tıkla Kayıt Veri Katmanı
// ============================================================================

import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/network/dio_client.dart';
import '../../../core/network/mock_repository.dart';
import '../../../shared/models/event_dto.dart';
import '../../../shared/models/event_registration_dto.dart';
import '../../../shared/models/json_helpers.dart';
import '../domain/event_models.dart';

abstract interface class EventsRepository {
  Future<List<EventWithRegistration>> fetchEvents();
  Future<EventDto> fetchEventDetail(String eventId);
  Future<EventRegistrationDto> registerForEvent(String eventId);
}

class MockEventsRepository implements EventsRepository {
  MockEventsRepository(this._mockRepository);

  final MockRepository _mockRepository;
  final Map<String, EventRegistrationDto> _sessionRegistrations = {};

  @override
  Future<List<EventWithRegistration>> fetchEvents() async {
    final results = await Future.wait([
      _mockRepository.getEvents(),
      _mockRepository.getMyRegistrations(),
    ]);

    final events = results[0] as List<EventDto>;
    final mockRegs = results[1] as List<EventRegistrationDto>;

    final regByEventId = <String, EventRegistrationDto>{};
    for (final reg in mockRegs) {
      final key = reg.eventId ?? reg.event?.id;
      if (key != null && key.isNotEmpty) {
        regByEventId[key] = reg;
      }
    }
    regByEventId.addAll(_sessionRegistrations);

    return events
        .map(
          (e) =>
              EventWithRegistration(event: e, registration: regByEventId[e.id]),
        )
        .toList(growable: false);
  }

  @override
  Future<EventDto> fetchEventDetail(String eventId) async {
    final events = await _mockRepository.getEvents();
    return events.firstWhere(
      (e) => e.id == eventId,
      orElse: () => throw const NotFoundException(
        message: 'İstenen etkinlik bulunamadı.',
      ),
    );
  }

  @override
  Future<EventRegistrationDto> registerForEvent(String eventId) async {
    // Mevcutsa aynı bileti döndür (çift kayıt önleme).
    if (_sessionRegistrations.containsKey(eventId)) {
      return _sessionRegistrations[eventId]!;
    }

    final random = Random.secure();
    final hexToken = List.generate(
      24,
      (_) => random.nextInt(256).toRadixString(16).padLeft(2, '0'),
    ).join();

    final created = EventRegistrationDto(
      id: 'reg_mock_${DateTime.now().millisecondsSinceEpoch}',
      eventId: eventId,
      qrToken: hexToken,
      qrPayload: 'YYU-EVT:$eventId:$hexToken',
      status: 'REGISTERED',
      createdAt: DateTime.now().toUtc(),
    );
    _sessionRegistrations[eventId] = created;
    return created;
  }
}

class RemoteEventsRepository implements EventsRepository {
  const RemoteEventsRepository(this._dioClient);

  final DioClient _dioClient;

  @override
  Future<List<EventWithRegistration>> fetchEvents() async {
    try {
      final responses = await Future.wait([
        _dioClient.get<Map<String, dynamic>>('/events'),
        _dioClient.get<Map<String, dynamic>>('/me/registrations'),
      ]);

      final events = JsonHelpers.parseList(
        _extractList(responses[0].data),
        EventDto.fromJson,
      );
      final registrations = JsonHelpers.parseList(
        _extractList(responses[1].data),
        EventRegistrationDto.fromJson,
      );

      final regByEventId = <String, EventRegistrationDto>{};
      for (final reg in registrations) {
        final key = reg.eventId ?? reg.event?.id;
        if (key != null && key.isNotEmpty) {
          regByEventId[key] = reg;
        }
      }

      return events
          .map(
            (e) => EventWithRegistration(
              event: e,
              registration: regByEventId[e.id],
            ),
          )
          .toList(growable: false);
    } on AppException {
      rethrow;
    } catch (_) {
      throw const UnknownAppException(
        message: 'Etkinlikler yüklenemedi. Lütfen tekrar deneyin.',
      );
    }
  }

  @override
  Future<EventDto> fetchEventDetail(String eventId) async {
    try {
      final response = await _dioClient.get<Map<String, dynamic>>(
        '/events/$eventId',
      );
      final data = response.data?['data'];
      final map = JsonHelpers.asMapNullable(data ?? response.data);
      if (map == null) {
        throw const NotFoundException(message: 'Etkinlik detayı bulunamadı.');
      }
      return EventDto.fromJson(map);
    } on AppException {
      rethrow;
    } catch (_) {
      throw const UnknownAppException(message: 'Etkinlik detayı alınamadı.');
    }
  }

  @override
  Future<EventRegistrationDto> registerForEvent(String eventId) async {
    try {
      final response = await _dioClient.post<Map<String, dynamic>>(
        '/events/$eventId/register',
      );
      final data = response.data?['data'];
      final map = JsonHelpers.asMapNullable(data ?? response.data);
      if (map == null) {
        throw const UnknownAppException(message: 'Kayıt yanıtı doğrulanamadı.');
      }
      return EventRegistrationDto.fromJson(map);
    } on AppException {
      rethrow;
    } catch (_) {
      throw const UnknownAppException(
        message: 'Etkinliğe kayıt sırasında bir hata oluştu.',
      );
    }
  }

  dynamic _extractList(Map<String, dynamic>? body) {
    final data = body?['data'];
    if (data is Map<String, dynamic> && data['items'] is List) {
      return data['items'];
    }
    return data ?? const <dynamic>[];
  }
}

final eventsRepositoryProvider = Provider<EventsRepository>((ref) {
  if (ref.watch(useMockApiProvider)) {
    return MockEventsRepository(ref.watch(mockRepositoryProvider));
  }
  return RemoteEventsRepository(ref.watch(dioClientProvider));
});
