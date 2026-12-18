import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/network/dio_client.dart';
import '../../../core/network/mock_repository.dart';
import '../../../shared/models/event_dto.dart';
import '../../../shared/models/event_registration_dto.dart';
import '../../../shared/models/json_helpers.dart';
import '../domain/events_repository.dart';

/// Etkinlik listesi, detay, tek tıkla kayıt ve QR bilet verilerini
/// merkezi [DioClient] veya [MockRepository] üzerinden sağlar.
class EventsRepositoryImpl implements EventsRepository {
  EventsRepositoryImpl({
    required this._dioClient,
    required this._mockRepository,
    required this._useMockApi,
  });

  final DioClient _dioClient;
  final MockRepository _mockRepository;
  final bool _useMockApi;

  /// Mock modda yapılan yeni kayıtları oturum boyunca hafızada tutar.
  final Map<String, EventRegistrationDto> _mockRegistrationsByEventId = {};

  @override
  Future<List<EventDto>> getEvents() async {
    if (_useMockApi) {
      return _mockRepository.getEvents();
    }

    final response = await _dioClient.get<dynamic>('/events');
    return JsonHelpers.parseList(
      _unwrapData(response.data),
      EventDto.fromJson,
    );
  }

  @override
  Future<EventDto> getEventDetail(String eventId) async {
    if (_useMockApi) {
      final events = await _mockRepository.getEvents();
      for (final event in events) {
        if (event.id == eventId) {
          return event;
        }
      }
      throw const NotFoundException(message: 'Etkinlik bulunamadı.');
    }

    final response = await _dioClient.get<dynamic>('/events/$eventId');
    final map = JsonHelpers.asMapNullable(_unwrapData(response.data));
    if (map == null) {
      throw const ServerException(message: 'Etkinlik detayı okunamadı.');
    }
    return EventDto.fromJson(map);
  }

  @override
  Future<List<EventRegistrationDto>> getMyRegistrations() async {
    if (_useMockApi) {
      final baseList = await _mockRepository.getMyRegistrations();
      final byEventId = <String, EventRegistrationDto>{};
      for (final reg in baseList) {
        final key = reg.eventId ?? reg.event?.id ?? reg.id;
        byEventId[key] = reg;
      }
      byEventId.addAll(_mockRegistrationsByEventId);
      return byEventId.values.toList();
    }

    final response = await _dioClient.get<dynamic>('/me/registrations');
    return JsonHelpers.parseList(
      _unwrapData(response.data),
      EventRegistrationDto.fromJson,
    );
  }

  @override
  Future<EventRegistrationDto> registerForEvent(String eventId) async {
    if (_useMockApi) {
      final existing = await getMyRegistrations();
      for (final reg in existing) {
        final regEventId = reg.eventId ?? reg.event?.id;
        if (regEventId == eventId &&
            EventRegistrationStatus.fromApi(reg.status) !=
                EventRegistrationStatus.cancelled) {
          return reg;
        }
      }

      final event = await getEventDetail(eventId);
      final qrToken = _generateMockCryptographicToken();
      final created = EventRegistrationDto(
        id: 'reg_mock_${DateTime.now().millisecondsSinceEpoch}',
        eventId: eventId,
        qrToken: qrToken,
        qrPayload: 'YYU-EVT:$eventId:$qrToken',
        status: 'REGISTERED',
        createdAt: DateTime.now().toUtc(),
        event: event,
      );
      _mockRegistrationsByEventId[eventId] = created;
      return created;
    }

    final response = await _dioClient.post<dynamic>('/events/$eventId/register');
    final map = JsonHelpers.asMapNullable(_unwrapData(response.data));
    if (map == null) {
      throw const ServerException(message: 'Kayıt yanıtı okunamadı.');
    }
    return EventRegistrationDto.fromJson(map);
  }

  String _generateMockCryptographicToken() {
    final random = Random.secure();
    const hexChars = '0123456789abcdef';
    return List.generate(48, (_) => hexChars[random.nextInt(16)]).join();
  }

  dynamic _unwrapData(dynamic body) {
    if (body is Map<String, dynamic> && body.containsKey('data')) {
      return body['data'];
    }
    return body;
  }
}

final eventsRepositoryProvider = Provider<EventsRepository>((ref) {
  return EventsRepositoryImpl(
    dioClient: ref.watch(dioClientProvider),
    mockRepository: ref.watch(mockRepositoryProvider),
    useMockApi: ref.watch(useMockApiProvider),
  );
});
