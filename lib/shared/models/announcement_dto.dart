import 'json_helpers.dart';

/// Duyuru yazarı alt DTO modeli.
class AnnouncementAuthorDto {
  const AnnouncementAuthorDto({
    required this.id,
    required this.fullName,
  });

  final String id;
  final String fullName;

  factory AnnouncementAuthorDto.fromJson(Map<String, dynamic> json) {
    return AnnouncementAuthorDto(
      id: JsonHelpers.parseRequiredString(
        json,
        'id',
        context: 'AnnouncementAuthorDto',
      ),
      fullName: JsonHelpers.parseRequiredString(
        json,
        'fullName',
        context: 'AnnouncementAuthorDto',
      ),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'fullName': fullName,
    };
  }
}

/// Duyuru DTO modeli.
class AnnouncementDto {
  const AnnouncementDto({
    required this.id,
    required this.title,
    required this.slug,
    required this.content,
    required this.isPinned,
    this.publishedAt,
    this.author,
  });

  final String id;
  final String title;
  final String slug;
  final String content;
  final bool isPinned;
  final DateTime? publishedAt;
  final AnnouncementAuthorDto? author;

  factory AnnouncementDto.fromJson(Map<String, dynamic> json) {
    final authorMap = JsonHelpers.asMapNullable(json['author']);

    return AnnouncementDto(
      id: JsonHelpers.parseRequiredString(
        json,
        'id',
        context: 'AnnouncementDto',
      ),
      title: JsonHelpers.parseRequiredString(
        json,
        'title',
        context: 'AnnouncementDto',
      ),
      slug: JsonHelpers.parseRequiredString(
        json,
        'slug',
        context: 'AnnouncementDto',
      ),
      content: JsonHelpers.parseRequiredString(
        json,
        'content',
        context: 'AnnouncementDto',
      ),
      isPinned: JsonHelpers.parseRequiredBool(
        json,
        'isPinned',
        context: 'AnnouncementDto',
      ),
      publishedAt: JsonHelpers.parseDateTimeNullable(json['publishedAt']),
      author:
          authorMap != null ? AnnouncementAuthorDto.fromJson(authorMap) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'slug': slug,
      'content': content,
      'isPinned': isPinned,
      if (publishedAt != null) 'publishedAt': publishedAt!.toIso8601String(),
      if (author != null) 'author': author!.toJson(),
    };
  }
}
