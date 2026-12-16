// ============================================================================
// DOSYA: lib/features/blog/data/blog_repository.dart
// GÖREV: Issue #10 — Blog, Teknik Makale ve Haberler Veri Katmanı
// ============================================================================

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/network/dio_client.dart';
import '../../../core/network/mock_repository.dart';
import '../../../shared/models/blog_post_dto.dart';
import '../../../shared/models/json_helpers.dart';

abstract interface class BlogRepository {
  Future<List<BlogPostDto>> fetchPosts();
  Future<BlogPostDto> fetchPostBySlug(String slug);
}

class MockBlogRepository implements BlogRepository {
  const MockBlogRepository(this._mockRepository);

  final MockRepository _mockRepository;

  @override
  Future<List<BlogPostDto>> fetchPosts() => _mockRepository.getBlogPosts();

  @override
  Future<BlogPostDto> fetchPostBySlug(String slug) async {
    final posts = await _mockRepository.getBlogPosts();
    return posts.firstWhere(
      (p) => p.slug == slug,
      orElse: () =>
          throw const NotFoundException(message: 'İstenen makale bulunamadı.'),
    );
  }
}

class RemoteBlogRepository implements BlogRepository {
  const RemoteBlogRepository(this._dioClient);

  final DioClient _dioClient;

  @override
  Future<List<BlogPostDto>> fetchPosts() async {
    try {
      final response = await _dioClient.get<Map<String, dynamic>>(
        '/blog/posts',
      );
      final data = response.data?['data'];
      final list = (data is Map<String, dynamic> && data['items'] is List)
          ? data['items']
          : (data ?? const <dynamic>[]);
      return JsonHelpers.parseList(list, BlogPostDto.fromJson);
    } on AppException {
      rethrow;
    } catch (_) {
      throw const UnknownAppException(
        message: 'Blog yazıları yüklenemedi. Lütfen tekrar deneyin.',
      );
    }
  }

  @override
  Future<BlogPostDto> fetchPostBySlug(String slug) async {
    try {
      final response = await _dioClient.get<Map<String, dynamic>>(
        '/blog/posts/$slug',
      );
      final data = response.data?['data'];
      final map = JsonHelpers.asMapNullable(data ?? response.data);
      if (map == null) {
        throw const NotFoundException(message: 'Makale bulunamadı.');
      }
      return BlogPostDto.fromJson(map);
    } on AppException {
      rethrow;
    } catch (_) {
      throw const UnknownAppException(message: 'Makale içeriği alınamadı.');
    }
  }
}

final blogRepositoryProvider = Provider<BlogRepository>((ref) {
  if (ref.watch(useMockApiProvider)) {
    return MockBlogRepository(ref.watch(mockRepositoryProvider));
  }
  return RemoteBlogRepository(ref.watch(dioClientProvider));
});
