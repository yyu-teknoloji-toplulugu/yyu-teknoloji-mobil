// ============================================================================
// DOSYA: test/features/blog/blog_screens_test.dart
// GÖREV: Issue #10 — Blog, Teknik Makale, Haberler ve XSS Güvenlik Testleri
// ============================================================================

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yyu_teknoloji_mobil/core/router/route_names.dart';
import 'package:yyu_teknoloji_mobil/features/blog/data/blog_repository.dart';
import 'package:yyu_teknoloji_mobil/features/blog/presentation/screens/article_detail_screen.dart';
import 'package:yyu_teknoloji_mobil/features/blog/presentation/screens/blog_screen.dart';
import 'package:yyu_teknoloji_mobil/features/blog/presentation/widgets/safe_markdown_view.dart';
import 'package:yyu_teknoloji_mobil/shared/models/blog_post_dto.dart';

class _FakeBlogRepository implements BlogRepository {
  static const _posts = [
    BlogPostDto(
      id: 'post_1',
      title: 'Flutter ve Riverpod Mimarisi',
      slug: 'flutter-riverpod-mimarisi',
      excerpt: 'Temiz katmanlı mobil uygulama rehberi.',
      readingTimeMinutes: 5,
      contentType: BlogContentType.technicalArticle,
      category: BlogCategoryDto(id: 'cat_1', name: 'Mobil', slug: 'mobil'),
      author: BlogAuthorDto(id: 'usr_1', fullName: 'Deniz Bilici'),
      contentMd: '# Giriş\nBu rehber **temiz mimariyi** anlatır.',
    ),
    BlogPostDto(
      id: 'post_2',
      title: 'Bahar Dönemi Hackathon Duyurusu',
      slug: 'bahar-hackathon-duyurusu',
      excerpt: 'Başvurular açıldı.',
      readingTimeMinutes: 2,
      contentType: BlogContentType.news,
      contentMd: 'Detaylar yakında.',
    ),
  ];

  @override
  Future<List<BlogPostDto>> fetchPosts() async => _posts;

  @override
  Future<BlogPostDto> fetchPostBySlug(String slug) async =>
      _posts.firstWhere((p) => p.slug == slug);
}

Widget _buildBlogTestApp() {
  final router = GoRouter(
    initialLocation: RouteNames.blog,
    routes: [
      GoRoute(
        path: RouteNames.blog,
        builder: (context, state) => const BlogScreen(),
      ),
      GoRoute(
        path: '/blog/:slug',
        builder: (context, state) =>
            ArticleDetailScreen(slug: state.pathParameters['slug']!),
      ),
    ],
  );

  return ProviderScope(
    overrides: [
      blogRepositoryProvider.overrideWithValue(_FakeBlogRepository()),
    ],
    child: MaterialApp.router(routerConfig: router),
  );
}

void main() {
  test('SafeMarkdownView ham HTML ve script etiketlerini temizler', () {
    const dirty =
        '# Başlık\n<script>alert("xss")</script>Güvenli metin <b>kalın</b>';
    final clean = SafeMarkdownView.sanitize(dirty);
    expect(clean.contains('<script>'), isFalse);
    expect(clean.contains('<b>'), isFalse);
    expect(clean.contains('Güvenli metin'), isTrue);
  });

  testWidgets('BlogScreen filtreleme ve makale okuma geçişi çalışır', (
    tester,
  ) async {
    await tester.pumpWidget(_buildBlogTestApp());
    await tester.pumpAndSettle();

    expect(find.text('Flutter ve Riverpod Mimarisi'), findsOneWidget);
    expect(find.text('Bahar Dönemi Hackathon Duyurusu'), findsOneWidget);

    // Sadece Haberler filtresi
    await tester.tap(find.byKey(const Key('blog_filter_NEWS')));
    await tester.pumpAndSettle();

    expect(find.text('Flutter ve Riverpod Mimarisi'), findsNothing);
    expect(find.text('Bahar Dönemi Hackathon Duyurusu'), findsOneWidget);

    // Tümü filtresine dön ve makale detayına git
    await tester.tap(find.byKey(const Key('blog_filter_ALL')));
    await tester.pumpAndSettle();

    await tester.tap(
      find.byKey(const Key('blog_card_flutter-riverpod-mimarisi')),
    );
    await tester.pumpAndSettle();

    expect(find.text('Makale'), findsOneWidget);
    expect(find.text('Giriş'), findsOneWidget);
  });
}
