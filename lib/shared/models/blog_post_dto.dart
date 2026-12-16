import 'json_helpers.dart';

/// Blog yazarı alt DTO modeli.
/// Detay yanıtında `department` alanı bulunabilir.
class BlogAuthorDto {
  const BlogAuthorDto({
    required this.id,
    required this.fullName,
    this.avatarUrl,
    this.department,
  });

  final String id;
  final String fullName;
  final String? avatarUrl;
  final String? department;

  factory BlogAuthorDto.fromJson(Map<String, dynamic> json) {
    return BlogAuthorDto(
      id: JsonHelpers.parseRequiredString(
        json,
        'id',
        context: 'BlogAuthorDto',
      ),
      fullName: JsonHelpers.parseRequiredString(
        json,
        'fullName',
        context: 'BlogAuthorDto',
      ),
      avatarUrl: json['avatarUrl'] as String?,
      department: json['department'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'fullName': fullName,
      if (avatarUrl != null) 'avatarUrl': avatarUrl,
      if (department != null) 'department': department,
    };
  }
}

/// Blog kategorisi alt DTO modeli.
class BlogCategoryDto {
  const BlogCategoryDto({
    required this.id,
    required this.name,
    required this.slug,
  });

  final String id;
  final String name;
  final String slug;

  factory BlogCategoryDto.fromJson(Map<String, dynamic> json) {
    return BlogCategoryDto(
      id: JsonHelpers.parseRequiredString(
        json,
        'id',
        context: 'BlogCategoryDto',
      ),
      name: JsonHelpers.parseRequiredString(
        json,
        'name',
        context: 'BlogCategoryDto',
      ),
      slug: JsonHelpers.parseRequiredString(
        json,
        'slug',
        context: 'BlogCategoryDto',
      ),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'slug': slug,
    };
  }
}

/// Blog etiketi alt DTO modeli.
class BlogTagDto {
  const BlogTagDto({
    required this.id,
    required this.name,
    required this.slug,
  });

  final String id;
  final String name;
  final String slug;

  factory BlogTagDto.fromJson(Map<String, dynamic> json) {
    return BlogTagDto(
      id: JsonHelpers.parseRequiredString(json, 'id', context: 'BlogTagDto'),
      name:
          JsonHelpers.parseRequiredString(json, 'name', context: 'BlogTagDto'),
      slug:
          JsonHelpers.parseRequiredString(json, 'slug', context: 'BlogTagDto'),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'slug': slug,
    };
  }
}

/// Blog içerik türü enum'ı.
enum BlogContentType {
  blog('BLOG'),
  technicalArticle('TECHNICAL_ARTICLE'),
  news('NEWS');

  const BlogContentType(this.value);
  final String value;

  static BlogContentType? fromString(String? value) {
    if (value == null) return null;
    for (final type in BlogContentType.values) {
      if (type.value == value.toUpperCase()) {
        return type;
      }
    }
    return null;
  }
}

/// Blog yazısı DTO modeli.
/// Liste ve detay yanıtlarını destekler (`contentMd`, `status`, `updatedAt` detayda bulunur).
class BlogPostDto {
  const BlogPostDto({
    required this.id,
    required this.title,
    required this.slug,
    this.excerpt,
    this.coverImageUrl,
    this.readingTimeMinutes,
    this.publishedAt,
    this.contentType,
    this.author,
    this.category,
    this.tags = const [],
    this.contentMd,
    this.status,
    this.updatedAt,
  });

  final String id;
  final String title;
  final String slug;
  final String? excerpt;
  final String? coverImageUrl;
  final int? readingTimeMinutes;
  final DateTime? publishedAt;
  final BlogContentType? contentType;
  final BlogAuthorDto? author;
  final BlogCategoryDto? category;
  final List<BlogTagDto> tags;

  /// Detay yanıtında bulunur; liste yanıtında null olabilir.
  final String? contentMd;

  /// Detay yanıtında bulunur; backend enum değerleri doğrulanmadığı için String olarak tutulur.
  final String? status;
  final DateTime? updatedAt;

  factory BlogPostDto.fromJson(Map<String, dynamic> json) {
    final authorMap = JsonHelpers.asMapNullable(json['author']);
    final categoryMap = JsonHelpers.asMapNullable(json['category']);

    return BlogPostDto(
      id: JsonHelpers.parseRequiredString(json, 'id', context: 'BlogPostDto'),
      title: JsonHelpers.parseRequiredString(
        json,
        'title',
        context: 'BlogPostDto',
      ),
      slug: JsonHelpers.parseRequiredString(
        json,
        'slug',
        context: 'BlogPostDto',
      ),
      excerpt: json['excerpt'] as String?,
      coverImageUrl: json['coverImageUrl'] as String?,
      readingTimeMinutes: (json['readingTimeMinutes'] as num?)?.toInt(),
      publishedAt: JsonHelpers.parseDateTimeNullable(json['publishedAt']),
      contentType:
          BlogContentType.fromString(json['contentType'] as String?),
      author: authorMap != null ? BlogAuthorDto.fromJson(authorMap) : null,
      category:
          categoryMap != null ? BlogCategoryDto.fromJson(categoryMap) : null,
      tags: JsonHelpers.parseList(json['tags'], BlogTagDto.fromJson),
      contentMd: json['contentMd'] as String?,
      status: json['status'] as String?,
      updatedAt: JsonHelpers.parseDateTimeNullable(json['updatedAt']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'slug': slug,
      if (excerpt != null) 'excerpt': excerpt,
      if (coverImageUrl != null) 'coverImageUrl': coverImageUrl,
      if (readingTimeMinutes != null) 'readingTimeMinutes': readingTimeMinutes,
      if (publishedAt != null) 'publishedAt': publishedAt!.toIso8601String(),
      if (contentType != null) 'contentType': contentType!.value,
      if (author != null) 'author': author!.toJson(),
      if (category != null) 'category': category!.toJson(),
      'tags': tags.map((t) => t.toJson()).toList(),
      if (contentMd != null) 'contentMd': contentMd,
      if (status != null) 'status': status,
      if (updatedAt != null) 'updatedAt': updatedAt!.toIso8601String(),
    };
  }
}
