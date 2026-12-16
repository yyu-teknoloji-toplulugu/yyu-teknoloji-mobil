// ============================================================================
// DOSYA: lib/features/blog/presentation/screens/article_detail_screen.dart
// GÖREV: Issue #10 — Blog / Teknik Makale Okuma Ekranı (`/blog/:slug`)
// ============================================================================

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/widgets/error_view.dart';
import '../../../../shared/widgets/loading_view.dart';
import '../providers/blog_controller.dart';
import '../widgets/safe_markdown_view.dart';

class ArticleDetailScreen extends ConsumerWidget {
  const ArticleDetailScreen({super.key, required this.slug});

  final String slug;

  static const Color _navy900 = Color(0xFF0B1F3A);
  static const Color _electric600 = Color(0xFF1D5EFF);
  static const Color _electric100 = Color(0xFFE8F0FF);
  static const Color _gray50 = Color(0xFFF6F8FB);
  static const Color _gray200 = Color(0xFFDCE3EE);
  static const Color _gray600 = Color(0xFF4E5D75);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final blogAsync = ref.watch(blogControllerProvider);

    return Scaffold(
      backgroundColor: _gray50,
      appBar: AppBar(title: const Text('Makale')),
      body: blogAsync.when(
        loading: () => const LoadingView(message: 'Makale yükleniyor...'),
        error: (error, _) => ErrorView(
          message: error.toString(),
          onRetry: () => ref.read(blogControllerProvider.notifier).refresh(),
        ),
        data: (_) {
          final post = ref
              .read(blogControllerProvider.notifier)
              .findBySlug(slug);
          if (post == null) {
            return ErrorView(
              message: 'İstenen makale bulunamadı.',
              onRetry: () =>
                  ref.read(blogControllerProvider.notifier).refresh(),
            );
          }

          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              if (post.category != null)
                Align(
                  alignment: Alignment.centerLeft,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: _electric100,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      post.category!.name,
                      style: const TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: _electric600,
                      ),
                    ),
                  ),
                ),
              const SizedBox(height: 10),
              Text(
                post.title,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: _navy900,
                  height: 1.25,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                [
                  if (post.author != null) post.author!.fullName,
                  if (post.readingTimeMinutes != null)
                    '${post.readingTimeMinutes} dk okuma',
                ].join(' • '),
                style: const TextStyle(
                  fontSize: 13,
                  color: _gray600,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
                  border: Border.all(color: _gray200),
                ),
                child: SafeMarkdownView(
                  markdown: post.contentMd ?? post.excerpt ?? '',
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
