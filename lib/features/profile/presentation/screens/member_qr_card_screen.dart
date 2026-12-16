// ============================================================================
// DOSYA: lib/features/profile/presentation/screens/member_qr_card_screen.dart
// GÖREV: Issue #8 — Tam Ekran Dijital QR Üye Kimlik Kartı (`/profile/qr-card`)
// TASARIM REFERANSI: docs/design/NAVIGATION.md Bölüm 5 & Issue #5
// ============================================================================
//
// ÖĞRENME NOTU:
// Etkinlik veya toplantı girişinde görevlinin kamerayla rahat okutabilmesi için:
// 1. Alt navigasyon çubuğu gizlenir (bağımsız üst seviye GoRoute).
// 2. Beyaz çerçeveli büyük (216x216) yüksek kontrastlı QR kod gösterilir.
// 3. Ham `qr_token` ekrana açık metin olarak basılmaz; yalnızca maskelenmiş
//    doğrulama kodu (`YYU-••••-XXXX`) gösterilir.

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../shared/widgets/error_view.dart';
import '../../../../shared/widgets/loading_view.dart';
import '../../domain/member_profile.dart';
import '../providers/profile_controller.dart';
import '../widgets/digital_member_qr_card.dart';
import '../widgets/qr_code_view.dart';

class MemberQrCardScreen extends ConsumerWidget {
  const MemberQrCardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileAsync = ref.watch(profileControllerProvider);

    return Scaffold(
      backgroundColor: ProfilePalette.navy950,
      appBar: AppBar(
        backgroundColor: ProfilePalette.navy950,
        foregroundColor: ProfilePalette.white,
        systemOverlayStyle: SystemUiOverlayStyle.light,
        elevation: 0,
        title: const Text(
          'Dijital Üye Kimlik Kartı',
          style: TextStyle(
            color: ProfilePalette.white,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: profileAsync.when(
        loading: () =>
            const LoadingView(message: 'Kimlik kartı hazırlanıyor...'),
        error: (error, _) => ErrorView(
          message: error.toString(),
          onRetry: () =>
              ref.read(profileControllerProvider.notifier).refreshProfile(),
        ),
        data: (member) => DecoratedBox(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                ProfilePalette.navy950,
                ProfilePalette.navy900,
                ProfilePalette.navy800,
              ],
            ),
          ),
          child: SafeArea(
            top: false,
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 400),
                  child: Container(
                    decoration: BoxDecoration(
                      color: ProfilePalette.white,
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // 1. Koyu lacivert üst kimlik bandı
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(20),
                          decoration: const BoxDecoration(
                            borderRadius: BorderRadius.vertical(
                              top: Radius.circular(24),
                            ),
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                ProfilePalette.navy900,
                                ProfilePalette.navy800,
                              ],
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  const Expanded(
                                    child: Text(
                                      'YYÜ TEKNOLOJİ TOPLULUĞU',
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w800,
                                        color: ProfilePalette.turquoise400,
                                        letterSpacing: 1.1,
                                      ),
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: ProfilePalette.electric600,
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                    child: Text(
                                      member.roleLabel,
                                      style: const TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                        color: ProfilePalette.white,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: AppSpacing.md),
                              Text(
                                member.fullName,
                                style: const TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.w800,
                                  color: ProfilePalette.white,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${member.department} • ${member.gradeLabel}',
                                style: const TextStyle(
                                  fontSize: 13,
                                  color: ProfilePalette.gray300,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                member.committee,
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w600,
                                  color: ProfilePalette.turquoise400,
                                ),
                              ),
                            ],
                          ),
                        ),

                        // 2. Yüksek kontrastlı büyük QR kod alanı
                        Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            children: [
                              Container(
                                key: const Key('fullscreen_qr_container'),
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: ProfilePalette.white,
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                    color: ProfilePalette.navy900,
                                    width: 2,
                                  ),
                                ),
                                child: SecureQrCodeView(
                                  qrToken: member.memberQrToken,
                                  size: 216,
                                ),
                              ),
                              const SizedBox(height: 20),

                              // Üyelik Kodu & Maskelenmiş Kriptografik Doğrulama Özeti
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(AppSpacing.md),
                                decoration: BoxDecoration(
                                  color: ProfilePalette.gray50,
                                  borderRadius: BorderRadius.circular(
                                    AppSpacing.radiusMd,
                                  ),
                                  border: Border.all(
                                    color: ProfilePalette.gray200,
                                  ),
                                ),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: _IdMetaColumn(
                                        label: 'ÜYELİK KODU',
                                        value: member.membershipCode,
                                      ),
                                    ),
                                    Container(
                                      width: 1,
                                      height: 32,
                                      color: ProfilePalette.gray200,
                                    ),
                                    const SizedBox(width: AppSpacing.md),
                                    Expanded(
                                      child: _IdMetaColumn(
                                        label: 'DOĞRULAMA',
                                        value: QrTokenSecurity.formatMaskedCode(
                                          member.memberQrToken,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: AppSpacing.md),
                              const Text(
                                'Bu dijital kimlik kartı YYÜ Teknoloji Topluluğu toplantı, atölye ve kapı yoklamalarında görevliye okutularak kullanılır.',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 12.5,
                                  color: ProfilePalette.gray600,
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
        ),
      ),
    );
  }
}

class _IdMetaColumn extends StatelessWidget {
  const _IdMetaColumn({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.8,
            color: ProfilePalette.gray400,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          value,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: ProfilePalette.navy900,
          ),
        ),
      ],
    );
  }
}
