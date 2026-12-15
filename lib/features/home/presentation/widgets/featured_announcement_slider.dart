import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/data/icon_helper.dart';
import '../../../../shared/models/app_models.dart';
import '../../../../shared/widgets/tech_visual_banner.dart';

/// Ana akış üst kısmındaki öne çıkan duyuru ve haber slider alanı.
class FeaturedAnnouncementSlider extends StatefulWidget {
  const FeaturedAnnouncementSlider({
    super.key,
    required this.announcements,
  });

  final List<AnnouncementModel> announcements;

  @override
  State<FeaturedAnnouncementSlider> createState() =>
      _FeaturedAnnouncementSliderState();
}

class _FeaturedAnnouncementSliderState
    extends State<FeaturedAnnouncementSlider> {
  late final PageController _pageController;
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(viewportFraction: 0.91);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: 204,
          child: PageView.builder(
            controller: _pageController,
            itemCount: widget.announcements.length,
            onPageChanged: (index) => setState(() => _currentIndex = index),
            itemBuilder: (context, index) {
              final item = widget.announcements[index];
              return Padding(
                padding: EdgeInsets.only(
                  left: index == 0 ? 0 : AppSpacing.sm,
                  right: index == widget.announcements.length - 1
                      ? 0
                      : AppSpacing.xs,
                ),
                child: GestureDetector(
                  onTap: () => context.push(item.targetRoute),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: AppRadii.heroCard,
                      boxShadow: AppColors.shadowMd,
                    ),
                    child: TechVisualBanner(
                      height: 204,
                      theme: item.visualTheme,
                      icon: resolveTechIcon(item.iconKey),
                      borderRadius: AppRadii.heroCard,
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.xl),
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
                                    color: AppColors.turquoise400.withValues(
                                      alpha: 0.16,
                                    ),
                                    borderRadius: AppRadii.pill,
                                    border: Border.all(
                                      color: AppColors.turquoise400.withValues(
                                        alpha: 0.35,
                                      ),
                                    ),
                                  ),
                                  child: Text(
                                    item.tag,
                                    style: textTheme.labelSmall?.copyWith(
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: 0.8,
                                      color: AppColors.turquoise400,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: AppSpacing.md),
                            Text(
                              item.title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: textTheme.titleLarge?.copyWith(
                                color: AppColors.white,
                                fontWeight: FontWeight.w700,
                                height: 1.25,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              item.subtitle,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: textTheme.bodySmall?.copyWith(
                                color: AppColors.gray300,
                                height: 1.4,
                              ),
                            ),
                            const Spacer(),
                            Row(
                              children: [
                                Icon(
                                  Icons.schedule_rounded,
                                  size: 14,
                                  color: AppColors.turquoise400.withValues(
                                    alpha: 0.9,
                                  ),
                                ),
                                const SizedBox(width: 5),
                                Expanded(
                                  child: Text(
                                    item.dateLabel,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: textTheme.labelSmall?.copyWith(
                                      color: AppColors.electric100,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 6,
                                  ),
                                  decoration: const BoxDecoration(
                                    color: AppColors.white,
                                    borderRadius: AppRadii.pill,
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        item.ctaLabel,
                                        style: textTheme.labelSmall?.copyWith(
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.navy900,
                                        ),
                                      ),
                                      const SizedBox(width: 4),
                                      const Icon(
                                        Icons.arrow_forward_rounded,
                                        size: 13,
                                        color: AppColors.electric600,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(widget.announcements.length, (index) {
            final isActive = index == _currentIndex;
            return AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOut,
              margin: const EdgeInsets.symmetric(horizontal: 3),
              width: isActive ? 24 : 8,
              height: 7,
              decoration: BoxDecoration(
                color: isActive ? AppColors.electric600 : AppColors.gray300,
                borderRadius: AppRadii.pill,
              ),
            );
          }),
        ),
      ],
    );
  }
}
