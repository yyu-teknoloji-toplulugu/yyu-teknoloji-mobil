import '../../../shared/models/announcement_dto.dart';
import '../../../shared/models/blog_post_dto.dart';
import '../../../shared/models/paginated_response_dto.dart';

/// Blog, teknik makale ve haber listesi için filtre ve sayfalama parametreleri.
class BlogFilter {
  const BlogFilter({
    this.contentType,
    this.tagSlug,
    this.searchQuery = '',
    this.page = 1,
    this.limit = 10,
  });

  final BlogContentType? contentType;
  final String? tagSlug;
  final String searchQuery;
  final int page;
  final int limit;

  BlogFilter copyWith({
    BlogContentType? contentType,
    bool clearContentType = false,
    String? tagSlug,
    bool clearTagSlug = false,
    String? searchQuery,
    int? page,
    int? limit,
  }) {
    return BlogFilter(
      contentType:
          clearContentType ? null : (contentType ?? this.contentType),
      tagSlug: clearTagSlug ? null : (tagSlug ?? this.tagSlug),
      searchQuery: searchQuery ?? this.searchQuery,
      page: page ?? this.page,
      limit: limit ?? this.limit,
    );
  }
}

/// Blog, Teknik Makale ve Haberler okuma modülü veri sözleşmesi.
abstract interface class BlogRepository {
  Future<PaginatedResponseDto<BlogPostDto>> getPosts(BlogFilter filter);

  Future<BlogPostDto> getPostBySlug(String slug);

  Future<List<AnnouncementDto>> getAnnouncements();
}
