import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/data/icon_helper.dart';
import '../../../../shared/data/mock_app_state.dart';
import '../../../../shared/models/app_models.dart';
import '../../../../shared/widgets/app_status_badge.dart';
import '../../../../shared/widgets/tech_visual_banner.dart';

/// Temiz ve güvenli Markdown destekli Makale Okuma (Detay) Ekranı.
class ArticleDetailScreen extends ConsumerStatefulWidget {
  const ArticleDetailScreen({
    super.key,
    required this.slug,
  });

  final String slug;

  @override
  ConsumerState<ArticleDetailScreen> createState() =>
      _ArticleDetailScreenState();
}

class _ArticleDetailScreenState extends ConsumerState<ArticleDetailScreen> {
  double _fontScale = 1.0;

  @override
  Widget build(BuildContext context) {
    final articles = ref.watch(blogArticlesProvider);
    final bookmarks = ref.watch(bookmarkedArticlesProvider);
    final article = articles
        .where((a) => a.slug == widget.slug)
        .cast<BlogArticleModel?>()
        .firstOrNull;

    if (article == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Makale')),
        body: const Center(child: Text('Makale bulunamadı.')),
      );
    }

    final isBookmarked = bookmarks.contains(article.slug);
    final related = articles
        .where((a) => a.slug != article.slug)
        .take(2)
        .toList();
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: AppColors.white,
      appBar: AppBar(
        title: Text(article.contentType),
        actions: [
          IconButton(
            tooltip: 'Yazı boyutunu değiştir',
            onPressed: () {
              setState(() {
                _fontScale = _fontScale >= 1.2 ? 1.0 : _fontScale + 0.1;
              });
            },
            icon: const Icon(Icons.text_fields_rounded),
          ),
          IconButton(
            tooltip: isBookmarked ? 'Kaydedilenlerden çıkar' : 'Makaleyi kaydet',
            onPressed: () {
              ref
                  .read(bookmarkedArticlesProvider.notifier)
                  .toggle(article.slug);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    isBookmarked
                        ? 'Makale kaydedilenlerden çıkarıldı.'
                        : 'Makale okuma listene kaydedildi.',
                  ),
                  behavior: SnackBarBehavior.floating,
                  duration: const Duration(seconds: 2),
                ),
              );
            },
            icon: Icon(
              isBookmarked
                  ? Icons.bookmark_rounded
                  : Icons.bookmark_border_rounded,
              color: isBookmarked ? AppColors.electric600 : AppColors.navy900,
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: AppSpacing.xxxl),
        children: [
          // Üst Görsel Kapak
          TechVisualBanner(
            height: 196,
            theme: article.visualTheme,
            icon: resolveTechIcon(article.iconKey),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.xl),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Row(
                    children: [
                      AppStatusBadge(
                        label: article.category,
                        tone: AppBadgeTone.turquoise,
                        solid: true,
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.navy950.withValues(alpha: 0.55),
                          borderRadius: AppRadii.pill,
                        ),
                        child: Text(
                          '${article.readMinutes} dk okuma',
                          style: textTheme.labelSmall?.copyWith(
                            color: AppColors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text(
                    article.title,
                    style: textTheme.headlineMedium?.copyWith(
                      color: AppColors.white,
                      fontWeight: FontWeight.w700,
                      height: 1.25,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Yazar & Meta Bilgi Kartı
          Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.xl,
              AppSpacing.xl,
              AppSpacing.xl,
              AppSpacing.md,
            ),
            child: Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: AppColors.gray50,
                borderRadius: AppRadii.card,
                border: Border.all(color: AppColors.gray200),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 21,
                    backgroundColor: AppColors.navy900,
                    child: Text(
                      article.authorInitials,
                      style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.white,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          article.authorName,
                          style: textTheme.titleSmall?.copyWith(
                            color: AppColors.navy900,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          '${article.authorRole} • ${article.publishedAtLabel}',
                          style: textTheme.bodySmall?.copyWith(
                            color: AppColors.gray600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Etiketler
          Padding(
            padding: AppSpacing.pagePadding,
            child: Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.xs,
              children: article.tags.map((tag) {
                return Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: const BoxDecoration(
                    color: AppColors.electric50,
                    borderRadius: AppRadii.pill,
                  ),
                  child: Text(
                    '#$tag',
                    style: textTheme.labelSmall?.copyWith(
                      color: AppColors.electric600,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                );
              }).toList(),
            ),
          ),

          // Güvenli Markdown Gövde İçeriği (ham HTML çalıştırılmaz)
          Padding(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: MarkdownBody(
              data: article.markdownContent,
              selectable: true,
              styleSheet: MarkdownStyleSheet(
                h2: textTheme.titleLarge?.copyWith(
                  fontSize: 19 * _fontScale,
                  fontWeight: FontWeight.w700,
                  color: AppColors.navy900,
                  height: 1.4,
                ),
                h3: textTheme.titleMedium?.copyWith(
                  fontSize: 16.5 * _fontScale,
                  fontWeight: FontWeight.w700,
                  color: AppColors.navy800,
                  height: 1.4,
                ),
                p: textTheme.bodyLarge?.copyWith(
                  fontSize: 15.5 * _fontScale,
                  color: AppColors.gray900,
                  height: 1.7,
                ),
                listBullet: textTheme.bodyLarge?.copyWith(
                  fontSize: 15.5 * _fontScale,
                  color: AppColors.electric600,
                  fontWeight: FontWeight.w700,
                ),
                blockquote: textTheme.bodyMedium?.copyWith(
                  fontSize: 14.5 * _fontScale,
                  color: AppColors.navy900,
                  height: 1.55,
                ),
                blockquoteDecoration: const BoxDecoration(
                  color: AppColors.electric50,
                  borderRadius: AppRadii.button,
                  border: Border(
                    left: BorderSide(color: AppColors.electric600, width: 4),
                  ),
                ),
                blockquotePadding: const EdgeInsets.all(AppSpacing.md),
                code: TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 13 * _fontScale,
                  color: AppColors.navy900,
                  backgroundColor: AppColors.navy50,
                ),
                codeblockDecoration: BoxDecoration(
                  color: AppColors.navy50,
                  borderRadius: AppRadii.button,
                  border: Border.all(color: AppColors.navy100),
                ),
                codeblockPadding: const EdgeInsets.all(AppSpacing.lg),
              ),
            ),
          ),

          // İlgili Makaleler Bölümü
          if (related.isNotEmpty) ...[
            const Divider(height: 1),
            Container(
              color: AppColors.gray50,
              padding: const EdgeInsets.all(AppSpacing.xl),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'İlgili Makaleler & Haberler',
                    style: textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: AppColors.navy900,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  for (final item in related) ...[
                    Material(
                      color: AppColors.white,
                      borderRadius: AppRadii.card,
                      child: InkWell(
                        onTap: () => context.pushReplacement('/blog/${item.slug}'),
                        borderRadius: AppRadii.card,
                        child: Container(
                          padding: const EdgeInsets.all(AppSpacing.md),
                          decoration: BoxDecoration(
                            borderRadius: AppRadii.card,
                            border: Border.all(color: AppColors.gray200),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 44,
                                height: 44,
                                decoration: const BoxDecoration(
                                  color: AppColors.navy50,
                                  borderRadius: AppRadii.button,
                                ),
                                child: Icon(
                                  resolveTechIcon(item.iconKey),
                                  color: AppColors.navy900,
                                  size: 22,
                                ),
                              ),
                              const SizedBox(width: AppSpacing.md),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      item.title,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: textTheme.titleSmall?.copyWith(
                                        color: AppColors.navy900,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    const SizedBox(height: 3),
                                    Text(
                                      '${item.category} • ${item.readMinutes} dk okuma',
                                      style: textTheme.bodySmall?.copyWith(
                                        color: AppColors.gray400,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const Icon(
                                Icons.chevron_right_rounded,
                                color: AppColors.gray400,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                  ],
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
