import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yyu_teknoloji_mobil/features/blog/data/blog_repository_impl.dart';
import 'package:yyu_teknoloji_mobil/features/blog/domain/blog_repository.dart';
import 'package:yyu_teknoloji_mobil/features/blog/presentation/screens/blog_screen.dart';
import 'package:yyu_teknoloji_mobil/features/blog/presentation/widgets/safe_markdown_view.dart';
import 'package:yyu_teknoloji_mobil/shared/models/announcement_dto.dart';
import 'package:yyu_teknoloji_mobil/shared/models/blog_post_dto.dart';
import 'package:yyu_teknoloji_mobil/shared/models/paginated_response_dto.dart';

class _FakeBlogRepository implements BlogRepository {
  _FakeBlogRepository(this._posts);

  final List<BlogPostDto> _posts;

  @override
  Future<PaginatedResponseDto<BlogPostDto>> getPosts(BlogFilter filter) async {
    final filtered = _posts.where((p) {
      if (filter.contentType != null && p.contentType != filter.contentType) {
        return false;
      }
      if (filter.searchQuery.isNotEmpty &&
          !p.title.toLowerCase().contains(filter.searchQuery.toLowerCase())) {
        return false;
      }
      return true;
    }).toList();

    return PaginatedResponseDto(
      data: filtered,
      meta: PaginationMetaDto(
        page: filter.page,
        limit: filter.limit,
        total: filtered.length,
        totalPages: 1,
      ),
    );
  }

  @override
  Future<BlogPostDto> getPostBySlug(String slug) async {
    return _posts.firstWhere((p) => p.slug == slug);
  }

  @override
  Future<List<AnnouncementDto>> getAnnouncements() async => const [];
}

void main() {
  group('SafeMarkdownView ve URL Doğrulama', () {
    test('yalnızca güvenli http/https URL adreslerini kabul eder', () {
      expect(isSafeExternalUrl('https://yyu.edu.tr/duyuru'), isTrue);
      expect(isSafeExternalUrl('http://example.com'), isTrue);
      expect(isSafeExternalUrl('javascript:alert(1)'), isFalse);
      expect(isSafeExternalUrl('data:text/html,<script>'), isFalse);
      expect(isSafeExternalUrl(''), isFalse);
    });

    testWidgets('ham HTML etiketlerini temizleyip başlıkları render eder', (
      tester,
    ) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: SafeMarkdownView(
              markdown: '# Başlık\n<script>alert(1)</script>Güvenli metin',
            ),
          ),
        ),
      );

      expect(find.text('Başlık'), findsOneWidget);
      expect(find.text('alert(1)Güvenli metin'), findsOneWidget);
    });
  });

  group('BlogScreen', () {
    testWidgets('kategori filtresi ve arama ile yazıları filtreler', (
      tester,
    ) async {
      final repo = _FakeBlogRepository([
        const BlogPostDto(
          id: '1',
          title: 'Dart 3 Yenilikleri',
          slug: 'dart-3',
          contentType: BlogContentType.technicalArticle,
          readingTimeMinutes: 4,
        ),
        const BlogPostDto(
          id: '2',
          title: 'Bahar Şenliği Haberi',
          slug: 'bahar-senligi',
          contentType: BlogContentType.news,
          readingTimeMinutes: 2,
        ),
      ]);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            blogRepositoryProvider.overrideWithValue(repo),
          ],
          child: const MaterialApp(home: BlogScreen()),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Dart 3 Yenilikleri'), findsOneWidget);
      expect(find.text('Bahar Şenliği Haberi'), findsOneWidget);

      await tester.tap(find.text('Haberler'));
      await tester.pumpAndSettle();

      expect(find.text('Dart 3 Yenilikleri'), findsNothing);
      expect(find.text('Bahar Şenliği Haberi'), findsOneWidget);
    });
  });
}
