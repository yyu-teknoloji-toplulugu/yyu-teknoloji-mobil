// ============================================================================
// DOSYA: lib/features/blog/presentation/providers/blog_controller.dart
// GÖREV: Issue #10 — Blog / Makale / Haberler Riverpod Durum Yönetimi
// ============================================================================

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/models/blog_post_dto.dart';
import '../../data/blog_repository.dart';

class BlogController extends AsyncNotifier<List<BlogPostDto>> {
  @override
  Future<List<BlogPostDto>> build() {
    return ref.watch(blogRepositoryProvider).fetchPosts();
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref.read(blogRepositoryProvider).fetchPosts(),
    );
  }

  BlogPostDto? findBySlug(String slug) {
    final posts = state.value;
    if (posts == null) return null;
    for (final post in posts) {
      if (post.slug == slug) return post;
    }
    return null;
  }
}

final blogControllerProvider =
    AsyncNotifierProvider<BlogController, List<BlogPostDto>>(
      BlogController.new,
    );
