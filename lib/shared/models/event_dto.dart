import 'json_helpers.dart';

/// Etkinlik komitesi alt DTO modeli.
class EventCommitteeDto {
  const EventCommitteeDto({
    required this.id,
    required this.name,
    this.slug,
  });

  final String id;
  final String name;
  final String? slug;

  factory EventCommitteeDto.fromJson(Map<String, dynamic> json) {
    return EventCommitteeDto(
      id: JsonHelpers.parseRequiredString(
        json,
        'id',
        context: 'EventCommitteeDto',
      ),
      name: JsonHelpers.parseRequiredString(
        json,
        'name',
        context: 'EventCommitteeDto',
      ),
      slug: json['slug'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      if (slug != null) 'slug': slug,
    };
  }
}

/// Etkinlik `_count` alt DTO modeli.
class EventCountDto {
  const EventCountDto({
    this.registrations,
  });

  final int? registrations;

  factory EventCountDto.fromJson(Map<String, dynamic> json) {
    return EventCountDto(
      registrations: (json['registrations'] as num?)?.toInt(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (registrations != null) 'registrations': registrations,
    };
  }
}

/// Etkinlik DTO modeli.
/// Liste ve detay yanıtlarını destekler (`description` detay yanıtında bulunur).
class EventDto {
  const EventDto({
    required this.id,
    required this.title,
    required this.slug,
    this.summary,
    this.description,
    this.location,
    this.coverImageUrl,
    this.startsAt,
    this.endsAt,
    this.capacity,
    required this.status,
    this.committee,
    this.count,
  });

  final String id;
  final String title;
  final String slug;
  final String? summary;

  /// Yalnızca detay yanıtında bulunur; liste yanıtında null olabilir.
  final String? description;
  final String? location;
  final String? coverImageUrl;
  final DateTime? startsAt;
  final DateTime? endsAt;
  final int? capacity;

  /// Backend enum değerleri doğrulanmadığı için String olarak tutulur.
  final String status;
  final EventCommitteeDto? committee;

  /// Backend `_count` JSON anahtarına karşılık gelir.
  final EventCountDto? count;

  factory EventDto.fromJson(Map<String, dynamic> json) {
    final committeeMap = JsonHelpers.asMapNullable(json['committee']);
    final countMap = JsonHelpers.asMapNullable(json['_count']);

    return EventDto(
      id: JsonHelpers.parseRequiredString(json, 'id', context: 'EventDto'),
      title:
          JsonHelpers.parseRequiredString(json, 'title', context: 'EventDto'),
      slug: JsonHelpers.parseRequiredString(json, 'slug', context: 'EventDto'),
      summary: json['summary'] as String?,
      description: json['description'] as String?,
      location: json['location'] as String?,
      coverImageUrl: json['coverImageUrl'] as String?,
      startsAt: JsonHelpers.parseDateTimeNullable(json['startsAt']),
      endsAt: JsonHelpers.parseDateTimeNullable(json['endsAt']),
      capacity: (json['capacity'] as num?)?.toInt(),
      status:
          JsonHelpers.parseRequiredString(json, 'status', context: 'EventDto'),
      committee:
          committeeMap != null ? EventCommitteeDto.fromJson(committeeMap) : null,
      count: countMap != null ? EventCountDto.fromJson(countMap) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'slug': slug,
      if (summary != null) 'summary': summary,
      if (description != null) 'description': description,
      if (location != null) 'location': location,
      if (coverImageUrl != null) 'coverImageUrl': coverImageUrl,
      if (startsAt != null) 'startsAt': startsAt!.toIso8601String(),
      if (endsAt != null) 'endsAt': endsAt!.toIso8601String(),
      if (capacity != null) 'capacity': capacity,
      'status': status,
      if (committee != null) 'committee': committee!.toJson(),
      if (count != null) '_count': count!.toJson(),
    };
  }
}
