// ============================================================================
// DOSYA: lib/features/blog/presentation/screens/blog_screen.dart
// GÖREV: Issue #10 — Blog, Teknik Makale ve Haberler Liste Ekranı
// ============================================================================

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/models/blog_post_dto.dart';
import '../../../../shared/widgets/empty_view.dart';
import '../../../../shared/widgets/error_view.dart';
import '../../../../shared/widgets/loading_view.dart';
import '../providers/blog_controller.dart';

class BlogScreen extends ConsumerStatefulWidget {
  const BlogScreen({super.key});

  @override
  ConsumerState<BlogScreen> createState() => _BlogScreenState();
}

class _BlogScreenState extends ConsumerState<BlogScreen> {
  final _searchController = TextEditingController();
  BlogContentType? _selectedType;
  String _query = '';

  static const Color _navy900 = Color(0xFF0B1F3A);
  static const Color _electric600 = Color(0xFF1D5EFF);
  static const Color _electric100 = Color(0xFFE8F0FF);
  static const Color _gray50 = Color(0xFFF6F8FB);
  static const Color _gray200 = Color(0xFFDCE3EE);
  static const Color _gray600 = Color(0xFF4E5D75);

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<BlogPostDto> _applyFilters(List<BlogPostDto> posts) {
    final normalized = _query.trim().toLowerCase();
    return posts
        .where((post) {
          if (_selectedType != null && post.contentType != _selectedType) {
            return false;
          }
          if (normalized.isEmpty) return true;
          return post.title.toLowerCase().contains(normalized) ||
              (post.excerpt ?? '').toLowerCase().contains(normalized) ||
              (post.category?.name ?? '').toLowerCase().contains(normalized);
        })
        .toList(growable: false);
  }

  String _typeLabel(BlogContentType? type) {
    return switch (type) {
      null => 'Tümü',
      BlogContentType.blog => 'Blog',
      BlogContentType.technicalArticle => 'Teknik Makale',
      BlogContentType.news => 'Haberler',
    };
  }

  @override
  Widget build(BuildContext context) {
    final blogAsync = ref.watch(blogControllerProvider);

    return Scaffold(
      backgroundColor: _gray50,
      appBar: AppBar(title: const Text('Blog/Haberler')),
      body: blogAsync.when(
        loading: () => const LoadingView(message: 'İçerikler yükleniyor...'),
        error: (error, _) => ErrorView(
          message: error.toString(),
          onRetry: () => ref.read(blogControllerProvider.notifier).refresh(),
        ),
        data: (posts) {
          final filtered = _applyFilters(posts);
          final filterOptions = <BlogContentType?>[
            null,
            BlogContentType.blog,
            BlogContentType.technicalArticle,
            BlogContentType.news,
          ];

          return RefreshIndicator(
            onRefresh: () =>
                ref.read(blogControllerProvider.notifier).refresh(),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
              children: [
                TextField(
                  key: const Key('blog_search_field'),
                  controller: _searchController,
                  onChanged: (value) => setState(() => _query = value),
                  decoration: InputDecoration(
                    hintText: 'Makale, haber veya kategori ara...',
                    prefixIcon: const Icon(Icons.search_rounded),
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                      borderSide: const BorderSide(color: _gray200),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                      borderSide: const BorderSide(color: _gray200),
                    ),
                  ),
                ),
                const SizedBox(height: 12),

                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: filterOptions
                      .map((type) {
                        final selected = _selectedType == type;
                        return ChoiceChip(
                          key: Key('blog_filter_${type?.value ?? 'ALL'}'),
                          label: Text(_typeLabel(type)),
                          selected: selected,
                          selectedColor: _navy900,
                          labelStyle: TextStyle(
                            color: selected ? Colors.white : _gray600,
                            fontWeight: FontWeight.w600,
                          ),
                          onSelected: (_) =>
                              setState(() => _selectedType = type),
                        );
                      })
                      .toList(growable: false),
                ),
                const SizedBox(height: 16),

                if (filtered.isEmpty)
                  const EmptyView(
                    message: 'Bu filtreye uygun yazı bulunamadı.',
                    icon: Icons.article_outlined,
                  )
                else
                  for (final post in filtered) ...[
                    _BlogPostCard(
                      post: post,
                      typeLabel: _typeLabel(post.contentType),
                      onTap: () => context.push('/blog/${post.slug}'),
                    ),
                    const SizedBox(height: 12),
                  ],
              ],
            ),
          );
        },
      ),
    );
  }
}

class _BlogPostCard extends StatelessWidget {
  const _BlogPostCard({
    required this.post,
    required this.typeLabel,
    required this.onTap,
  });

  final BlogPostDto post;
  final String typeLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(AppSpacing.radiusLg);
    final readingMin = post.readingTimeMinutes ?? 3;

    return Material(
      color: Colors.white,
      shape: RoundedRectangleBorder(
        borderRadius: radius,
        side: const BorderSide(color: _BlogScreenState._gray200),
      ),
      child: InkWell(
        key: Key('blog_card_${post.slug}'),
        onTap: onTap,
        borderRadius: radius,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: _BlogScreenState._electric100,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      post.category?.name ?? typeLabel,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: _BlogScreenState._electric600,
                      ),
                    ),
                  ),
                  const Spacer(),
                  Text(
                    '$readingMin dk okuma',
                    style: const TextStyle(
                      fontSize: 12,
                      color: _BlogScreenState._gray600,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                post.title,
                style: const TextStyle(
                  fontSize: 16.5,
                  fontWeight: FontWeight.w700,
                  color: _BlogScreenState._navy900,
                ),
              ),
              if (post.excerpt != null && post.excerpt!.isNotEmpty) ...[
                const SizedBox(height: 6),
                Text(
                  post.excerpt!,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 13.5,
                    color: _BlogScreenState._gray600,
                    height: 1.4,
                  ),
                ),
              ],
              if (post.author != null) ...[
                const SizedBox(height: 10),
                Text(
                  'Yazar: ${post.author!.fullName}',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: _BlogScreenState._gray600,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
