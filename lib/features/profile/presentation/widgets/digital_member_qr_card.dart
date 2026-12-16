// ============================================================================
// DOSYA: lib/features/profile/presentation/widgets/digital_member_qr_card.dart
// GÖREV: Issue #8 — Profil Ekranındaki Etkileşimli Dijital QR Üye Kimlik Kartı
// TASARIM REFERANSI: Issue #5 Tasarım Sistemi & docs/design/DESIGN-SYSTEM.md
// ============================================================================
//
// ÖĞRENME NOTU:
// Bu kart profil sayfasında üyenin dijital topluluk kimliğini özet olarak gösterir.
// Karta dokunulduğunda (`onExpand`) `/profile/qr-card` tam ekran yüksek kontrastlı
// yoklama/doğrulama moduna geçilir.

import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../domain/member_profile.dart';
import 'qr_code_view.dart';

/// Profil modülü için kurumsal renk sabitleri (`docs/design/design-tokens.json`).
abstract final class ProfilePalette {
  static const Color navy950 = Color(0xFF071426);
  static const Color navy900 = Color(0xFF0B1F3A);
  static const Color navy800 = Color(0xFF132E54);
  static const Color navy50 = Color(0xFFE6EDF7);

  static const Color electric600 = Color(0xFF1D5EFF);
  static const Color electric100 = Color(0xFFE8F0FF);
  static const Color electric50 = Color(0xFFF0F5FF);

  static const Color turquoise700 = Color(0xFF008694);
  static const Color turquoise500 = Color(0xFF00B8C9);
  static const Color turquoise400 = Color(0xFF22D3E6);
  static const Color turquoise50 = Color(0xFFE0F9FC);

  static const Color white = Color(0xFFFFFFFF);
  static const Color gray50 = Color(0xFFF6F8FB);
  static const Color gray200 = Color(0xFFDCE3EE);
  static const Color gray300 = Color(0xFFC2CDDD);
  static const Color gray400 = Color(0xFF8B99AE);
  static const Color gray600 = Color(0xFF4E5D75);

  static const Color success = Color(0xFF0F9D76);
  static const Color successDark = Color(0xFF0B7A5C);
  static const Color successSurface = Color(0xFFE7F8F2);
  static const Color successBorder = Color(0xFFA7E6D1);

  static const Color error = Color(0xFFDC2626);
  static const Color errorDark = Color(0xFFB91C1C);
  static const Color errorBorder = Color(0xFFFCA5A5);
  static const Color errorSurface = Color(0xFFFEE2E2);
}

class DigitalMemberQrCard extends StatelessWidget {
  const DigitalMemberQrCard({
    super.key,
    required this.member,
    required this.onExpand,
  });

  final MemberProfile member;
  final VoidCallback onExpand;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(20);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        key: const Key('profile_digital_qr_card'),
        onTap: onExpand,
        borderRadius: radius,
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: radius,
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                ProfilePalette.navy950,
                ProfilePalette.navy900,
                ProfilePalette.navy800,
              ],
            ),
            border: Border.all(
              color: ProfilePalette.turquoise400.withValues(alpha: 0.30),
            ),
          ),
          child: ClipRRect(
            borderRadius: radius,
            child: Stack(
              children: [
                // Üst ince kurumsal elektrik mavisi -> turkuaz şerit
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  child: Container(
                    height: 4,
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          ProfilePalette.electric600,
                          ProfilePalette.turquoise500,
                        ],
                      ),
                    ),
                  ),
                ),
                // Sağ üst yumuşak ışıltı
                Positioned(
                  right: -30,
                  top: -30,
                  child: IgnorePointer(
                    child: Container(
                      width: 130,
                      height: 130,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          colors: [
                            ProfilePalette.electric600.withValues(alpha: 0.32),
                            ProfilePalette.electric600.withValues(alpha: 0),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Üst satır: Kurumsal marka + Aktif Üye rozeti
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'YYÜ TEKNOLOJİ',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w800,
                                    color: ProfilePalette.white,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                                Text(
                                  'TOPLULUĞU',
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                    color: ProfilePalette.turquoise400,
                                    letterSpacing: 1.6,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: ProfilePalette.success.withValues(
                                alpha: 0.2,
                              ),
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(
                                color: ProfilePalette.successBorder.withValues(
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
                                    color: ProfilePalette.turquoise400,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 5),
                                Text(
                                  member.isActive ? 'AKTİF ÜYE' : 'PASİF',
                                  style: const TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 0.8,
                                    color: ProfilePalette.white,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.lg),

                      // Orta satır: Üye kimlik özeti + Mini Kriptografik QR
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'DİJİTAL ÜYE KİMLİK KARTI',
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w600,
                                    letterSpacing: 1.1,
                                    color: ProfilePalette.gray300,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  member.fullName,
                                  style: const TextStyle(
                                    fontSize: 19,
                                    fontWeight: FontWeight.w800,
                                    color: ProfilePalette.white,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  member.committee,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: ProfilePalette.turquoise400,
                                  ),
                                ),
                                const SizedBox(height: AppSpacing.md),
                                const Text(
                                  'ÜYELİK NO',
                                  style: TextStyle(
                                    fontSize: 9.5,
                                    fontWeight: FontWeight.w600,
                                    letterSpacing: 0.9,
                                    color: ProfilePalette.gray400,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  member.membershipCode,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 0.8,
                                    color: ProfilePalette.electric100,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: AppSpacing.md),
                          // Yüksek kontrastlı mini QR kutusu
                          Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: ProfilePalette.white,
                              borderRadius: BorderRadius.circular(
                                AppSpacing.radiusMd,
                              ),
                              border: Border.all(
                                color: ProfilePalette.turquoise400,
                                width: 1.5,
                              ),
                            ),
                            child: SecureQrCodeView(
                              qrToken: member.memberQrToken,
                              size: 84,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.md),

                      // Alt bilgi şeridi
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: ProfilePalette.white.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(
                            AppSpacing.radiusMd,
                          ),
                        ),
                        child: const Row(
                          children: [
                            Icon(
                              Icons.fullscreen_rounded,
                              size: 16,
                              color: ProfilePalette.turquoise400,
                            ),
                            SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                'Tam ekran yüksek kontrastlı QR kimlik için dokun',
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w500,
                                  color: ProfilePalette.electric100,
                                ),
                              ),
                            ),
                            Icon(
                              Icons.arrow_forward_ios_rounded,
                              size: 12,
                              color: ProfilePalette.turquoise400,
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
      ),
    );
  }
}
