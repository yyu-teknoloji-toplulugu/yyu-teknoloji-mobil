import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';

enum BrandWordmarkVariant { appBar, cardDark, compactLight }

/// Resmî logo kesinleşene kadar tek doğruluk kaynağı tipografik marka bileşeni.
class BrandWordmark extends StatelessWidget {
  const BrandWordmark({
    super.key,
    this.variant = BrandWordmarkVariant.appBar,
  });

  final BrandWordmarkVariant variant;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    switch (variant) {
      case BrandWordmarkVariant.appBar:
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 4,
              height: 28,
              decoration: const BoxDecoration(
                gradient: AppColors.brandAccentGradient,
                borderRadius: AppRadii.pill,
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'YYÜ TEKNOLOJİ',
                  style: textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.2,
                    height: 1.1,
                    color: AppColors.navy900,
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  'TOPLULUĞU',
                  style: textTheme.labelSmall?.copyWith(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.4,
                    height: 1.1,
                    color: AppColors.turquoise700,
                  ),
                ),
              ],
            ),
          ],
        );

      case BrandWordmarkVariant.cardDark:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'VAN YÜZÜNCÜ YIL ÜNİVERSİTESİ',
              style: textTheme.labelSmall?.copyWith(
                fontSize: 9.5,
                fontWeight: FontWeight.w600,
                letterSpacing: 1.5,
                color: AppColors.turquoise400,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              'YYÜ TEKNOLOJİ TOPLULUĞU',
              style: textTheme.labelLarge?.copyWith(
                fontSize: 13.5,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.6,
                color: AppColors.white,
              ),
            ),
          ],
        );

      case BrandWordmarkVariant.compactLight:
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 3.5,
              height: 18,
              decoration: const BoxDecoration(
                gradient: AppColors.brandAccentGradient,
                borderRadius: AppRadii.pill,
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Text(
              'YYÜ TEKNOLOJİ TOPLULUĞU',
              style: textTheme.labelMedium?.copyWith(
                fontWeight: FontWeight.w800,
                letterSpacing: 0.8,
                color: AppColors.navy900,
              ),
            ),
          ],
        );
    }
  }
}
