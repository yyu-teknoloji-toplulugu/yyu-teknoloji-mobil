import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/data/mock_app_state.dart';
import '../../../../shared/widgets/app_empty_state.dart';
import '../../../../shared/widgets/notification_icon_button.dart';
import '../widgets/article_card.dart';

/// Modül 3: Blog, Makale & Haberler ekranı (arama çubuğu, yatay kategori/etiket filtreleri, görselli makale kartları).
class BlogScreen extends ConsumerStatefulWidget {
  const BlogScreen({super.key});

  @override
  ConsumerState<BlogScreen> createState() => _BlogScreenState();
}

class _BlogScreenState extends ConsumerState<BlogScreen> {
  static const List<String> _categories = [
    'Tümü',
    'Haber',
    'Flutter',
    'Yapay Zeka',
    'Siber Güvenlik',
    'Backend',
    'Kariyer',
    'Topluluk',
    'Kayıtlılar',
  ];

  final TextEditingController _searchController = TextEditingController();
  String _selectedCategory = 'Tümü';
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final articles = ref.watch(blogArticlesProvider);
    final bookmarks = ref.watch(bookmarkedArticlesProvider);

    final normalizedQuery = _query.trim().toLowerCase();
    final filtered = articles.where((article) {
      final matchesCategory = switch (_selectedCategory) {
        'Tümü' => true,
        'Haber' => article.contentType == 'Haber',
        'Kayıtlılar' => bookmarks.contains(article.slug),
        _ =>
          article.category == _selectedCategory ||
              article.tags.contains(_selectedCategory),
      };

      if (!matchesCategory) return false;
      if (normalizedQuery.isEmpty) return true;

      return article.title.toLowerCase().contains(normalizedQuery) ||
          article.excerpt.toLowerCase().contains(normalizedQuery) ||
          article.authorName.toLowerCase().contains(normalizedQuery) ||
          article.tags.any((t) => t.toLowerCase().contains(normalizedQuery));
    }).toList();

    return Scaffold(
      appBar: AppBar(
        titleSpacing: AppSpacing.xl,
        title: const Text('Blog & Haberler'),
        actions: const [NotificationIconButton()],
      ),
      body: Column(
        children: [
          // Üst Arama Çubuğu + Yatay Kategori/Etiket Filtreleri
          Container(
            color: AppColors.white,
            padding: const EdgeInsets.only(
              top: AppSpacing.md,
              bottom: AppSpacing.md,
            ),
            child: Column(
              children: [
                Padding(
                  padding: AppSpacing.pagePadding,
                  child: TextField(
                    controller: _searchController,
                    onChanged: (value) => setState(() => _query = value),
                    decoration: InputDecoration(
                      hintText: 'Makale, haber, etiket veya yazar ara...',
                      fillColor: AppColors.gray50,
                      prefixIcon: const Icon(
                        Icons.search_rounded,
                        color: AppColors.gray400,
                      ),
                      suffixIcon: _query.isNotEmpty
                          ? IconButton(
                              tooltip: 'Aramayı temizle',
                              onPressed: () {
                                _searchController.clear();
                                setState(() => _query = '');
                              },
                              icon: const Icon(
                                Icons.close_rounded,
                                size: 20,
                                color: AppColors.gray400,
                              ),
                            )
                          : null,
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                SizedBox(
                  height: 38,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: AppSpacing.pagePadding,
                    itemCount: _categories.length,
                    separatorBuilder: (_, __) =>
                        const SizedBox(width: AppSpacing.sm),
                    itemBuilder: (context, index) {
                      final category = _categories[index];
                      final isSelected = category == _selectedCategory;
                      return ChoiceChip(
                        label: Text(category),
                        selected: isSelected,
                        showCheckmark: false,
                        onSelected: (_) =>
                            setState(() => _selectedCategory = category),
                        backgroundColor: AppColors.white,
                        selectedColor: AppColors.electric600,
                        side: BorderSide(
                          color: isSelected
                              ? AppColors.electric600
                              : AppColors.gray200,
                        ),
                        shape: const StadiumBorder(),
                        labelStyle: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: isSelected
                              ? AppColors.white
                              : AppColors.gray600,
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),

          // Makale Kartları Listesi
          Expanded(
            child: filtered.isEmpty
                ? AppEmptyState(
                    icon: Icons.article_outlined,
                    title: 'Aramana uygun içerik bulunamadı',
                    description:
                        'Farklı anahtar kelimeler deneyebilir veya kategori filtresini sıfırlayabilirsin.',
                    actionLabel: 'Filtreleri Temizle',
                    onAction: () {
                      _searchController.clear();
                      setState(() {
                        _query = '';
                        _selectedCategory = 'Tümü';
                      });
                    },
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.xl,
                      AppSpacing.lg,
                      AppSpacing.xl,
                      AppSpacing.xxxl,
                    ),
                    itemCount: filtered.length,
                    separatorBuilder: (_, __) =>
                        const SizedBox(height: AppSpacing.lg),
                    itemBuilder: (context, index) {
                      final article = filtered[index];
                      return ArticleCard(
                        article: article,
                        isBookmarked: bookmarks.contains(article.slug),
                        onTap: () => context.push('/blog/${article.slug}'),
                        onToggleBookmark: () => ref
                            .read(bookmarkedArticlesProvider.notifier)
                            .toggle(article.slug),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
