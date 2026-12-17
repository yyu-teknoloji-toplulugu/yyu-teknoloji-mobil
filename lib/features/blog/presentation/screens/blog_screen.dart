import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/models/blog_post_dto.dart';
import '../../../../shared/widgets/empty_view.dart';
import '../../../../shared/widgets/error_view.dart';
import '../../../../shared/widgets/loading_view.dart';
import '../providers/blog_controller.dart';

/// Kategori sekmeleri, etiket filtresi, arama ve sayfalama destekli
/// Blog, Teknik Makale ve Haberler ekranı.
class BlogScreen extends ConsumerStatefulWidget {
  const BlogScreen({super.key});

  @override
  ConsumerState<BlogScreen> createState() => _BlogScreenState();
}

class _BlogScreenState extends ConsumerState<BlogScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final filter = ref.watch(blogFilterProvider);
    final postsAsync = ref.watch(blogPostsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Blog/Haberler'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.sm,
              AppSpacing.md,
              AppSpacing.xs,
            ),
            child: TextField(
              controller: _searchController,
              onChanged: (value) {
                ref.read(blogFilterProvider.notifier).setSearchQuery(value);
              },
              decoration: InputDecoration(
                hintText: 'Yazı, makale veya etiket ara...',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: filter.searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear_rounded),
                        onPressed: () {
                          _searchController.clear();
                          ref
                              .read(blogFilterProvider.notifier)
                              .setSearchQuery('');
                        },
                      )
                    : null,
                isDense: true,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
                ),
              ),
            ),
          ),
          _CategoryFilterBar(
            selectedType: filter.contentType,
            onSelected: (type) {
              ref.read(blogFilterProvider.notifier).setContentType(type);
            },
          ),
          Expanded(
            child: postsAsync.when(
              loading: () =>
                  const LoadingView(message: 'İçerikler yükleniyor...'),
              error: (err, _) => ErrorView(
                message: err.toString(),
                onRetry: () => ref.invalidate(blogPostsProvider),
              ),
              data: (paginated) {
                final posts = paginated.data;
                final tags = _collectUniqueTags(posts);

                return RefreshIndicator(
                  onRefresh: () async {
                    ref.invalidate(blogPostsProvider);
                    await ref.read(blogPostsProvider.future);
                  },
                  child: Column(
                    children: [
                      if (tags.isNotEmpty)
                        _TagFilterBar(
                          tags: tags,
                          selectedSlug: filter.tagSlug,
                          onSelected: (slug) {
                            ref
                                .read(blogFilterProvider.notifier)
                                .setTagSlug(slug);
                          },
                        ),
                      Expanded(
                        child: posts.isEmpty
                            ? ListView(
                                physics:
                                    const AlwaysScrollableScrollPhysics(),
                                children: const [
                                  SizedBox(height: 100),
                                  EmptyView(
                                    message:
                                        'Aramanıza uygun yazı veya haber bulunamadı.',
                                    icon: Icons.article_outlined,
                                  ),
                                ],
                              )
                            : ListView.separated(
                                physics:
                                    const AlwaysScrollableScrollPhysics(),
                                padding: const EdgeInsets.all(AppSpacing.md),
                                itemCount: posts.length +
                                    (paginated.meta.totalPages > 1 ? 1 : 0),
                                separatorBuilder: (_, _) =>
                                    const SizedBox(height: AppSpacing.sm + 4),
                                itemBuilder: (context, index) {
                                  if (index == posts.length) {
                                    return _PaginationBar(
                                      page: paginated.meta.page,
                                      totalPages: paginated.meta.totalPages,
                                      onPageChanged: (newPage) {
                                        ref
                                            .read(blogFilterProvider.notifier)
                                            .setPage(newPage);
                                      },
                                    );
                                  }
                                  return _BlogPostCard(post: posts[index]);
                                },
                              ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  List<BlogTagDto> _collectUniqueTags(List<BlogPostDto> posts) {
    final map = <String, BlogTagDto>{};
    for (final post in posts) {
      for (final tag in post.tags) {
        map[tag.slug] = tag;
      }
    }
    return map.values.toList();
  }
}

class _CategoryFilterBar extends StatelessWidget {
  const _CategoryFilterBar({
    required this.selectedType,
    required this.onSelected,
  });

  final BlogContentType? selectedType;
  final void Function(BlogContentType?) onSelected;

  @override
  Widget build(BuildContext context) {
    final options = <(String, BlogContentType?)>[
      ('Tümü', null),
      ('Blog', BlogContentType.blog),
      ('Teknik Makale', BlogContentType.technicalArticle),
      ('Haberler', BlogContentType.news),
    ];

    return SizedBox(
      height: 46,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
        scrollDirection: Axis.horizontal,
        itemCount: options.length,
        separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.sm),
        itemBuilder: (context, index) {
          final (label, type) = options[index];
          return ChoiceChip(
            label: Text(label),
            selected: selectedType == type,
            onSelected: (_) => onSelected(type),
          );
        },
      ),
    );
  }
}

class _TagFilterBar extends StatelessWidget {
  const _TagFilterBar({
    required this.tags,
    required this.selectedSlug,
    required this.onSelected,
  });

  final List<BlogTagDto> tags;
  final String? selectedSlug;
  final void Function(String?) onSelected;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 40,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
        scrollDirection: Axis.horizontal,
        itemCount: tags.length + 1,
        separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.xs + 2),
        itemBuilder: (context, index) {
          if (index == 0) {
            return FilterChip(
              label: const Text('#Tümü'),
              selected: selectedSlug == null,
              onSelected: (_) => onSelected(null),
            );
          }
          final tag = tags[index - 1];
          return FilterChip(
            label: Text('#${tag.name}'),
            selected: selectedSlug == tag.slug,
            onSelected: (_) =>
                onSelected(selectedSlug == tag.slug ? null : tag.slug),
          );
        },
      ),
    );
  }
}

class _BlogPostCard extends StatelessWidget {
  const _BlogPostCard({required this.post});

  final BlogPostDto post;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        onTap: () => context.push('/blog/${post.slug}'),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  if (post.category != null)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.sm,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        post.category!.name,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  const Spacer(),
                  if (post.readingTimeMinutes != null)
                    Text(
                      '${post.readingTimeMinutes} dk okuma',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                post.title,
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (post.excerpt != null && post.excerpt!.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.xs),
                Text(
                  post.excerpt!,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
              if (post.author != null) ...[
                const SizedBox(height: AppSpacing.sm + 2),
                Text(
                  post.author!.fullName,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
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

class _PaginationBar extends StatelessWidget {
  const _PaginationBar({
    required this.page,
    required this.totalPages,
    required this.onPageChanged,
  });

  final int page;
  final int totalPages;
  final void Function(int) onPageChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        OutlinedButton(
          onPressed: page > 1 ? () => onPageChanged(page - 1) : null,
          child: const Text('Önceki'),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          child: Text('Sayfa $page / $totalPages'),
        ),
        OutlinedButton(
          onPressed: page < totalPages ? () => onPageChanged(page + 1) : null,
          child: const Text('Sonraki'),
        ),
      ],
    );
  }
}
