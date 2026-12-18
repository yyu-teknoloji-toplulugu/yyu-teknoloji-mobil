import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/models/blog_post_dto.dart';
import '../../../../shared/models/paginated_response_dto.dart';
import '../../data/blog_repository_impl.dart';
import '../../domain/blog_repository.dart';

/// Blog/Haber listesi filtre durumunu yöneten notifier.
class BlogFilterNotifier extends Notifier<BlogFilter> {
  @override
  BlogFilter build() => const BlogFilter();

  void setContentType(BlogContentType? type) {
    state = state.copyWith(
      contentType: type,
      clearContentType: type == null,
      page: 1,
    );
  }

  void setTagSlug(String? tagSlug) {
    state = state.copyWith(
      tagSlug: tagSlug,
      clearTagSlug: tagSlug == null,
      page: 1,
    );
  }

  void setSearchQuery(String query) {
    state = state.copyWith(searchQuery: query, page: 1);
  }

  void setPage(int page) {
    state = state.copyWith(page: page);
  }

  void reset() {
    state = const BlogFilter();
  }
}

final blogFilterProvider = NotifierProvider<BlogFilterNotifier, BlogFilter>(
  BlogFilterNotifier.new,
);

/// Filtrelenmiş ve sayfalanmış blog/haber listesini sağlayan provider.
final blogPostsProvider =
    FutureProvider<PaginatedResponseDto<BlogPostDto>>((ref) {
  final filter = ref.watch(blogFilterProvider);
  return ref.watch(blogRepositoryProvider).getPosts(filter);
});

/// Seçili yazının detayını `slug` üzerinden sağlayan provider.
final blogPostDetailProvider =
    FutureProvider.family<BlogPostDto, String>((ref, slug) {
  return ref.watch(blogRepositoryProvider).getPostBySlug(slug);
});
