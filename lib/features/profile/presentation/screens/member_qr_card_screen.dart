import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/data/icon_helper.dart';
import '../../../../shared/data/mock_app_state.dart';
import '../../../../shared/widgets/app_status_badge.dart';
import '../../../../shared/widgets/brand_wordmark.dart';

/// Tam ekran yüksek kontrastlı Dijital QR Üye Kimlik Kartı ekranı.
class MemberQrCardScreen extends ConsumerWidget {
  const MemberQrCardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final member = ref.watch(memberProfileProvider);
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: AppColors.navy950,
      appBar: AppBar(
        backgroundColor: AppColors.navy950,
        foregroundColor: AppColors.white,
        shape: const Border(),
        title: Text(
          'Dijital Üye Kimlik Kartı',
          style: textTheme.titleLarge?.copyWith(color: AppColors.white),
        ),
      ),
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.brandHeroGradient),
        child: SafeArea(
          top: false,
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.xl),
              child: Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: AppRadii.modal,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.3),
                      blurRadius: 28,
                      offset: const Offset(0, 12),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    // Koyu lacivert üst kimlik bandı
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(AppSpacing.xl),
                      decoration: const BoxDecoration(
                        gradient: AppColors.deepTechGradient,
                        borderRadius: BorderRadius.vertical(
                          top: Radius.circular(AppRadii.xxl),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Expanded(
                                child: BrandWordmark(
                                  variant: BrandWordmarkVariant.cardDark,
                                ),
                              ),
                              AppStatusBadge(
                                label: member.isActive ? 'Aktif Üye' : 'Pasif',
                                tone: AppBadgeTone.success,
                                icon: Icons.verified_rounded,
                                solid: true,
                              ),
                            ],
                          ),
                          const SizedBox(height: AppSpacing.xl),
                          Row(
                            children: [
                              CircleAvatar(
                                radius: 28,
                                backgroundColor: AppColors.white,
                                child: Text(
                                  member.initials,
                                  style: textTheme.titleLarge?.copyWith(
                                    color: AppColors.navy900,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                              const SizedBox(width: AppSpacing.md),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      member.fullName,
                                      style: textTheme.titleLarge?.copyWith(
                                        color: AppColors.white,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      '${member.department} • ${member.gradeLabel}',
                                      style: textTheme.bodySmall?.copyWith(
                                        color: AppColors.electric100,
                                      ),
                                    ),
                                    Text(
                                      member.committee,
                                      style: textTheme.labelSmall?.copyWith(
                                        color: AppColors.turquoise400,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),

                    // Yüksek kontrastlı QR kod bölümü
                    Padding(
                      padding: const EdgeInsets.all(AppSpacing.xl),
                      child: Column(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(18),
                            decoration: BoxDecoration(
                              color: AppColors.white,
                              borderRadius: AppRadii.heroCard,
                              border: Border.all(
                                color: AppColors.navy900,
                                width: 2,
                              ),
                            ),
                            child: QrImageView(
                              data: member.memberQrToken,
                              version: QrVersions.auto,
                              size: 216,
                              backgroundColor: AppColors.white,
                              eyeStyle: const QrEyeStyle(
                                eyeShape: QrEyeShape.square,
                                color: Colors.black,
                              ),
                              dataModuleStyle: const QrDataModuleStyle(
                                dataModuleShape: QrDataModuleShape.square,
                                color: Colors.black,
                              ),
                              errorCorrectionLevel: QrErrorCorrectLevel.H,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(AppSpacing.md),
                            decoration: BoxDecoration(
                              color: AppColors.gray50,
                              borderRadius: AppRadii.button,
                              border: Border.all(color: AppColors.gray200),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: _IdMeta(
                                    label: 'ÜYELİK KODU',
                                    value: member.membershipCode,
                                  ),
                                ),
                                Container(
                                  width: 1,
                                  height: 30,
                                  color: AppColors.gray200,
                                ),
                                const SizedBox(width: AppSpacing.md),
                                Expanded(
                                  child: _IdMeta(
                                    label: 'DOĞRULAMA',
                                    value: formatMaskedVerificationCode(
                                      member.memberQrToken,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: AppSpacing.md),
                          Text(
                            'Bu dijital kimlik kartı YYÜ Teknoloji Topluluğu toplantı, atölye ve üye doğrulamalarında kullanılır.',
                            textAlign: TextAlign.center,
                            style: textTheme.bodySmall?.copyWith(
                              color: AppColors.gray600,
                              height: 1.45,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _IdMeta extends StatelessWidget {
  const _IdMeta({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: textTheme.labelSmall?.copyWith(
            fontSize: 9.5,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.8,
            color: AppColors.gray400,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: textTheme.labelMedium?.copyWith(
            color: AppColors.navy900,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}
