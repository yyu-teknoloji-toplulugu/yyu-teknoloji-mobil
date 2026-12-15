import 'event_dto.dart';
import 'json_helpers.dart';

/// Etkinlik kaydı DTO modeli.
/// Hem `POST /events/:id/register` hem de `GET /me/registrations` yanıtlarını destekler.
class EventRegistrationDto {
  const EventRegistrationDto({
    required this.id,
    this.eventId,
    required this.qrToken,
    this.qrPayload,
    required this.status,
    this.checkedInAt,
    this.createdAt,
    this.event,
  });

  final String id;

  /// `POST /events/:id/register` yanıtında doğrudan bulunur; liste yanıtında `event.id` üzerinden gelebilir.
  final String? eventId;
  final String qrToken;
  final String? qrPayload;

  /// Backend enum değerleri doğrulanmadığı için String olarak tutulur.
  final String status;
  final DateTime? checkedInAt;
  final DateTime? createdAt;

  /// `GET /me/registrations` yanıtında iç içe etkinlik nesnesi olarak bulunur.
  final EventDto? event;

  factory EventRegistrationDto.fromJson(Map<String, dynamic> json) {
    final eventMap = JsonHelpers.asMapNullable(json['event']);

    return EventRegistrationDto(
      id: JsonHelpers.parseRequiredString(
        json,
        'id',
        context: 'EventRegistrationDto',
      ),
      eventId: json['eventId']?.toString(),
      qrToken: JsonHelpers.parseRequiredString(
        json,
        'qrToken',
        context: 'EventRegistrationDto',
      ),
      qrPayload: json['qrPayload'] as String?,
      status: JsonHelpers.parseRequiredString(
        json,
        'status',
        context: 'EventRegistrationDto',
      ),
      checkedInAt: JsonHelpers.parseDateTimeNullable(json['checkedInAt']),
      createdAt: JsonHelpers.parseDateTimeNullable(json['createdAt']),
      event: eventMap != null ? EventDto.fromJson(eventMap) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      if (eventId != null) 'eventId': eventId,
      'qrToken': qrToken,
      if (qrPayload != null) 'qrPayload': qrPayload,
      'status': status,
      if (checkedInAt != null) 'checkedInAt': checkedInAt!.toIso8601String(),
      if (createdAt != null) 'createdAt': createdAt!.toIso8601String(),
      if (event != null) 'event': event!.toJson(),
    };
  }
}
