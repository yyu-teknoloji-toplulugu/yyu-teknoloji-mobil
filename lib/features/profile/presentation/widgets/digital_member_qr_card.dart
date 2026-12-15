import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/models/app_models.dart';
import '../../../../shared/widgets/brand_wordmark.dart';

/// Profil ekranında yer alan etkileşimli "Dijital QR Üye Kimlik Kartı" bileşeni.
class DigitalMemberQrCard extends StatelessWidget {
  const DigitalMemberQrCard({
    super.key,
    required this.member,
    required this.onExpand,
  });

  final MemberProfileModel member;
  final VoidCallback onExpand;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return GestureDetector(
      onTap: onExpand,
      child: Container(
        decoration: BoxDecoration(
          gradient: AppColors.brandHeroGradient,
          borderRadius: AppRadii.heroCard,
          boxShadow: AppColors.shadowMd,
          border: Border.all(
            color: AppColors.turquoise400.withValues(alpha: 0.28),
          ),
        ),
        child: ClipRRect(
          borderRadius: AppRadii.heroCard,
          child: Stack(
            children: [
              // Üst ince gradient aksan çizgisi
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: Container(
                  height: 4,
                  decoration: const BoxDecoration(
                    gradient: AppColors.brandAccentGradient,
                  ),
                ),
              ),
              // Dekoratif sağ üst ışıltı
              Positioned(
                right: -30,
                top: -30,
                child: Container(
                  width: 130,
                  height: 130,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        AppColors.electric600.withValues(alpha: 0.35),
                        AppColors.electric600.withValues(alpha: 0.0),
                      ],
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(AppSpacing.xl),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Expanded(
                          child: BrandWordmark(
                            variant: BrandWordmarkVariant.cardDark,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.success.withValues(alpha: 0.2),
                            borderRadius: AppRadii.pill,
                            border: Border.all(
                              color: AppColors.successBorder.withValues(
                                alpha: 0.5,
                              ),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Container(
                                width: 6,
                                height: 6,
                                decoration: const BoxDecoration(
                                  color: AppColors.turquoise400,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 5),
                              Text(
                                member.isActive ? 'AKTİF ÜYE' : 'PASİF',
                                style: textTheme.labelSmall?.copyWith(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.8,
                                  color: AppColors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.lg),

                    // Üye bilgisi + gömülü yüksek kontrastlı mini QR kod
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'DİJİTAL ÜYE KİMLİK KARTI',
                                style: textTheme.labelSmall?.copyWith(
                                  fontSize: 10,
                                  letterSpacing: 1.1,
                                  color: AppColors.gray300,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                member.fullName,
                                style: textTheme.titleLarge?.copyWith(
                                  color: AppColors.white,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                member.committee,
                                style: textTheme.bodySmall?.copyWith(
                                  color: AppColors.turquoise400,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: AppSpacing.md),
                              Text(
                                'ÜYELİK NO',
                                style: textTheme.labelSmall?.copyWith(
                                  fontSize: 9.5,
                                  letterSpacing: 0.9,
                                  color: AppColors.gray400,
                                ),
                              ),
                              Text(
                                member.membershipCode,
                                style: textTheme.labelMedium?.copyWith(
                                  color: AppColors.electric100,
                                  letterSpacing: 0.9,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        // Yüksek kontrastlı QR kutusu (yalnızca kriptografik memberQrToken)
                        Container(
                          padding: const EdgeInsets.all(7),
                          decoration: BoxDecoration(
                            color: AppColors.white,
                            borderRadius: AppRadii.button,
                            border: Border.all(
                              color: AppColors.turquoise400,
                              width: 1.5,
                            ),
                          ),
                          child: QrImageView(
                            data: member.memberQrToken,
                            version: QrVersions.auto,
                            size: 84,
                            backgroundColor: AppColors.white,
                            errorCorrectionLevel: QrErrorCorrectLevel.M,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.white.withValues(alpha: 0.08),
                        borderRadius: AppRadii.button,
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.fullscreen_rounded,
                            size: 16,
                            color: AppColors.turquoise400,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              'Tam ekran yüksek kontrastlı QR kimlik için dokun',
                              style: textTheme.labelSmall?.copyWith(
                                color: AppColors.electric100,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                          const Icon(
                            Icons.arrow_forward_ios_rounded,
                            size: 12,
                            color: AppColors.turquoise400,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
