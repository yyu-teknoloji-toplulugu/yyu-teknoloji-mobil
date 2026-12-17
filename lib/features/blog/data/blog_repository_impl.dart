import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/network/dio_client.dart';
import '../../../core/network/mock_repository.dart';
import '../../../shared/models/announcement_dto.dart';
import '../../../shared/models/blog_post_dto.dart';
import '../../../shared/models/json_helpers.dart';
import '../../../shared/models/paginated_response_dto.dart';
import '../domain/blog_repository.dart';

/// Blog/Makale/Haber verilerini merkezi [DioClient] veya [MockRepository]
/// üzerinden sağlar.
class BlogRepositoryImpl implements BlogRepository {
  BlogRepositoryImpl({
    required this._dioClient,
    required this._mockRepository,
    required this._useMockApi,
  });

  final DioClient _dioClient;
  final MockRepository _mockRepository;
  final bool _useMockApi;

  @override
  Future<PaginatedResponseDto<BlogPostDto>> getPosts(BlogFilter filter) async {
    if (_useMockApi) {
      final allPosts = await _mockRepository.getBlogPosts();
      final query = filter.searchQuery.trim().toLowerCase();

      final filtered = allPosts.where((post) {
        if (filter.contentType != null &&
            post.contentType != filter.contentType) {
          return false;
        }
        if (filter.tagSlug != null &&
            filter.tagSlug!.isNotEmpty &&
            !post.tags.any((t) => t.slug == filter.tagSlug)) {
          return false;
        }
        if (query.isNotEmpty) {
          final inTitle = post.title.toLowerCase().contains(query);
          final inExcerpt =
              (post.excerpt ?? '').toLowerCase().contains(query);
          final inCategory =
              (post.category?.name ?? '').toLowerCase().contains(query);
          final inTags =
              post.tags.any((t) => t.name.toLowerCase().contains(query));
          if (!inTitle && !inExcerpt && !inCategory && !inTags) {
            return false;
          }
        }
        return true;
      }).toList();

      final total = filtered.length;
      final limit = filter.limit.clamp(1, 50);
      final totalPages = total == 0 ? 1 : ((total + limit - 1) ~/ limit);
      final page = filter.page.clamp(1, totalPages);
      final start = (page - 1) * limit;
      final end = (start + limit).clamp(0, total);
      final pageItems =
          start < total ? filtered.sublist(start, end) : <BlogPostDto>[];

      return PaginatedResponseDto<BlogPostDto>(
        data: pageItems,
        meta: PaginationMetaDto(
          page: page,
          limit: limit,
          total: total,
          totalPages: totalPages,
        ),
      );
    }

    final response = await _dioClient.get<dynamic>(
      '/blog/posts',
      queryParameters: {
        'page': filter.page,
        'limit': filter.limit,
        if (filter.contentType != null) 'contentType': filter.contentType!.value,
        if (filter.tagSlug != null && filter.tagSlug!.isNotEmpty)
          'tag': filter.tagSlug,
        if (filter.searchQuery.trim().isNotEmpty)
          'q': filter.searchQuery.trim(),
      },
    );

    final map = JsonHelpers.asMapNullable(response.data);
    if (map == null) {
      throw const ServerException(message: 'Blog listesi okunamadı.');
    }
    return PaginatedResponseDto.fromJson(map, BlogPostDto.fromJson);
  }

  @override
  Future<BlogPostDto> getPostBySlug(String slug) async {
    if (_useMockApi) {
      final posts = await _mockRepository.getBlogPosts();
      for (final post in posts) {
        if (post.slug == slug) {
          if (post.contentMd != null && post.contentMd!.trim().isNotEmpty) {
            return post;
          }
          return BlogPostDto(
            id: post.id,
            title: post.title,
            slug: post.slug,
            excerpt: post.excerpt,
            coverImageUrl: post.coverImageUrl,
            readingTimeMinutes: post.readingTimeMinutes,
            publishedAt: post.publishedAt,
            contentType: post.contentType,
            author: post.author,
            category: post.category,
            tags: post.tags,
            contentMd: _buildMockMarkdown(post),
            status: post.status,
            updatedAt: post.updatedAt,
          );
        }
      }
      throw const NotFoundException(message: 'Yazı bulunamadı.');
    }

    final response = await _dioClient.get<dynamic>('/blog/posts/$slug');
    final body = response.data;
    final data = (body is Map<String, dynamic> && body.containsKey('data'))
        ? body['data']
        : body;
    final map = JsonHelpers.asMapNullable(data);
    if (map == null) {
      throw const ServerException(message: 'Yazı detayı okunamadı.');
    }
    return BlogPostDto.fromJson(map);
  }

  @override
  Future<List<AnnouncementDto>> getAnnouncements() async {
    if (_useMockApi) {
      return _mockRepository.getAnnouncements();
    }

    final response = await _dioClient.get<dynamic>('/announcements');
    final body = response.data;
    final data = (body is Map<String, dynamic> && body.containsKey('data'))
        ? body['data']
        : body;
    return JsonHelpers.parseList(data, AnnouncementDto.fromJson);
  }

  String _buildMockMarkdown(BlogPostDto post) {
    return '''
# ${post.title}

${post.excerpt ?? ''}

## Öne Çıkan Başlıklar
- **Topluluk Odaklı Geliştirme:** YYÜ Teknoloji Topluluğu projeleri açık ve modüler mimariyle geliştirilir.
- **Güvenlik Standartları:** Tüm içerikler güvenli şekilde ayrıştırılır ve doğrulanır.

```dart
// Örnek Dart 3 kullanımı
sealed class ContentState {}
```

Daha fazla bilgi için topluluk etkinliklerimizi takip edebilirsiniz.
''';
  }
}

final blogRepositoryProvider = Provider<BlogRepository>((ref) {
  return BlogRepositoryImpl(
    dioClient: ref.watch(dioClientProvider),
    mockRepository: ref.watch(mockRepositoryProvider),
    useMockApi: ref.watch(useMockApiProvider),
  );
});
