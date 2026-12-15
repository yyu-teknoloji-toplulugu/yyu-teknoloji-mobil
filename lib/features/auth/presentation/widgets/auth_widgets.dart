// ============================================================================
// DOSYA: lib/features/auth/presentation/widgets/auth_widgets.dart
// GÖREV: Issue #7 — Tasarım Sistemine Uygun Ortak Auth Bileşenleri
// TASARIM REFERANSI: docs/design/COMPONENTS.md & DESIGN-SYSTEM.md
// ============================================================================
//
// ÖĞRENME NOTU (Bileşenlere Ayırma - Modülerlik):
// Splash, Onboarding, Login ve Register ekranlarında tekrar eden marka başlığı
// (`BrandWordmark`), güvenli hata kutusu (`AuthStatusBanner`), üst etiketli giriş
// alanı (`AuthLabeledTextField`), birincil buton (`AuthPrimaryButton`) ve şifre
// güç göstergesini (`PasswordStrengthBar`) burada küçük parçalar halinde tanımlıyoruz.

import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../domain/auth_validators.dart';

/// `docs/design/design-tokens.json` ve `COMPONENTS.md` içindeki kurumsal renk sabitleri.
abstract final class AuthPalette {
  // Marka & Vurgu Renkleri
  static const Color navy950 = Color(0xFF071426);
  static const Color navy900 = Color(0xFF0B1F3A);
  static const Color navy800 = Color(0xFF132E54);
  static const Color navy100 = Color(0xFFE6EDF7);

  static const Color electric600 = Color(0xFF1D5EFF);
  static const Color electric700 = Color(0xFF1448CC);
  static const Color electric100 = Color(0xFFE8F0FF);

  static const Color turquoise700 = Color(0xFF008694);
  static const Color turquoise500 = Color(0xFF00B8C9);
  static const Color turquoise400 = Color(0xFF22D3E6);
  static const Color turquoise100 = Color(0xFFE0F9FC);

  // Nötr Yüzey & Metin Renkleri
  static const Color white = Color(0xFFFFFFFF);
  static const Color gray50 = Color(0xFFF6F8FB);
  static const Color gray100 = Color(0xFFEDF1F7);
  static const Color gray200 = Color(0xFFDCE3EE);
  static const Color gray300 = Color(0xFFC2CDDD);
  static const Color gray400 = Color(0xFF8B99AE);
  static const Color gray600 = Color(0xFF4E5D75);
  static const Color gray900 = Color(0xFF0F172A);

  // Durum (Semantic) Renkleri
  static const Color error = Color(0xFFDC2626);
  static const Color errorDark = Color(0xFFB91C1C);
  static const Color errorLight = Color(0xFFFEE2E2);
  static const Color errorBorder = Color(0xFFFCA5A5);
  static const Color errorSurface = Color(0xFFFFFBFB);

  static const Color warning = Color(0xFFD97706);
  static const Color warningDark = Color(0xFFB45309);

  static const Color success = Color(0xFF0F9D76);
  static const Color successDark = Color(0xFF0B7A5C);
}

/// Kurumsal metin tabanlı marka bileşeni (`YYÜ TEKNOLOJİ TOPLULUĞU`).
/// Referans: `docs/design/COMPONENTS.md` Bölüm 1.
class BrandWordmark extends StatelessWidget {
  const BrandWordmark.heroDark({super.key}) : _isHeroDark = true;
  const BrandWordmark.authLight({super.key}) : _isHeroDark = false;

  final bool _isHeroDark;

  @override
  Widget build(BuildContext context) {
    if (_isHeroDark) {
      // Splash ekranındaki koyu zeminli büyük kurumsal wordmark
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'VAN YÜZÜNCÜ YIL ÜNİVERSİTESİ',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: AuthPalette.turquoise400,
              letterSpacing: 1.8,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          const Text(
            'YYÜ TEKNOLOJİ',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 30,
              fontWeight: FontWeight.w800,
              color: AuthPalette.white,
              letterSpacing: -0.4,
              height: 1.15,
            ),
          ),
          const SizedBox(height: 2),
          const Text(
            'TOPLULUĞU',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w700,
              color: AuthPalette.electric100,
              letterSpacing: 2.0,
            ),
          ),
          const SizedBox(height: 14),
          // 56x3px elektrik mavisi -> turkuaz vurgu çizgisi
          Container(
            width: 56,
            height: 3,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(999),
              gradient: const LinearGradient(
                colors: [AuthPalette.electric600, AuthPalette.turquoise500],
              ),
            ),
          ),
        ],
      );
    }

    // Onboarding, Login ve Register ekranlarındaki açık zeminli kompakt yatay wordmark
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 4,
          height: 20,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(999),
            gradient: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [AuthPalette.electric600, AuthPalette.turquoise500],
            ),
          ),
        ),
        const SizedBox(width: 10),
        const Flexible(
          child: Text(
            'YYÜ TEKNOLOJİ TOPLULUĞU',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: AuthPalette.navy900,
              letterSpacing: 0.9,
            ),
          ),
        ),
      ],
    );
  }
}

/// Sunucu / ağ hatalarını teknik detay sızdırmadan gösteren hata banner'ı.
/// Referans: `docs/design/COMPONENTS.md` Bölüm 5.2 (`AppStatusBanner`).
class AuthStatusBanner extends StatelessWidget {
  const AuthStatusBanner({super.key, required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AuthPalette.errorLight,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        border: Border.all(color: AuthPalette.errorBorder),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline, size: 20, color: AuthPalette.error),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: AuthPalette.errorDark,
                height: 1.35,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Sabit üst etiketli (`Label`) standart form metin kutusu.
/// Referans: `docs/design/COMPONENTS.md` Bölüm 3 (`AppTextField`).
class AuthLabeledTextField extends StatelessWidget {
  const AuthLabeledTextField({
    super.key,
    required this.fieldKey,
    required this.label,
    required this.hintText,
    required this.controller,
    required this.prefixIcon,
    this.focusNode,
    this.validator,
    this.obscureText = false,
    this.enabled = true,
    this.keyboardType,
    this.textInputAction,
    this.textCapitalization = TextCapitalization.none,
    this.autofillHints,
    this.suffixIcon,
    this.onChanged,
    this.onFieldSubmitted,
  });

  final Key fieldKey;
  final String label;
  final String hintText;
  final TextEditingController controller;
  final IconData prefixIcon;
  final FocusNode? focusNode;
  final String? Function(String?)? validator;
  final bool obscureText;
  final bool enabled;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final TextCapitalization textCapitalization;
  final Iterable<String>? autofillHints;
  final Widget? suffixIcon;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onFieldSubmitted;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(AppSpacing.radiusMd);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Sabit üst etiket (mobilde okunabilirliği artırır)
        Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: AuthPalette.navy900,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        TextFormField(
          key: fieldKey,
          controller: controller,
          focusNode: focusNode,
          enabled: enabled,
          obscureText: obscureText,
          keyboardType: keyboardType,
          textInputAction: textInputAction,
          textCapitalization: textCapitalization,
          autofillHints: autofillHints,
          validator: validator,
          onChanged: onChanged,
          onFieldSubmitted: onFieldSubmitted,
          style: const TextStyle(fontSize: 15, color: AuthPalette.gray900),
          decoration: InputDecoration(
            hintText: hintText,
            hintStyle: const TextStyle(
              fontSize: 15,
              color: AuthPalette.gray400,
            ),
            filled: true,
            fillColor: enabled ? AuthPalette.white : AuthPalette.gray100,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 15,
            ),
            prefixIcon: Icon(prefixIcon, size: 20, color: AuthPalette.gray400),
            suffixIcon: suffixIcon,
            errorMaxLines: 2,
            errorStyle: const TextStyle(
              fontSize: 12,
              color: AuthPalette.errorDark,
            ),
            border: OutlineInputBorder(
              borderRadius: radius,
              borderSide: const BorderSide(color: AuthPalette.gray200),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: radius,
              borderSide: const BorderSide(color: AuthPalette.gray200),
            ),
            disabledBorder: OutlineInputBorder(
              borderRadius: radius,
              borderSide: const BorderSide(color: AuthPalette.gray200),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: radius,
              borderSide: const BorderSide(
                color: AuthPalette.electric600,
                width: 1.5,
              ),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: radius,
              borderSide: const BorderSide(
                color: AuthPalette.error,
                width: 1.5,
              ),
            ),
            focusedErrorBorder: OutlineInputBorder(
              borderRadius: radius,
              borderSide: const BorderSide(
                color: AuthPalette.error,
                width: 1.5,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// 52px yüksekliğinde, `shadow.cta` gölgeli ve spinner destekli birincil aksiyon butonu.
/// Referans: `docs/design/COMPONENTS.md` Bölüm 2 (`AppButton`).
class AuthPrimaryButton extends StatelessWidget {
  const AuthPrimaryButton({
    super.key,
    required this.buttonKey,
    required this.label,
    required this.isLoading,
    required this.onPressed,
  });

  final Key buttonKey;
  final String label;
  final bool isLoading;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(AppSpacing.radiusMd);

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: radius,
        // COMPONENTS.md Bölüm 2.2: shadow.cta (0 8px 20px rgba(29,94,255,0.24)),
        // yükleniyor/pasif durumda gölge kaldırılır.
        boxShadow: isLoading
            ? const []
            : [
                BoxShadow(
                  color: AuthPalette.electric600.withValues(alpha: 0.24),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ],
      ),
      child: SizedBox(
        width: double.infinity,
        height: 52,
        child: ElevatedButton(
          key: buttonKey,
          // `isLoading` iken `null` vererek butonu kilitleriz (çift istek engellenir).
          onPressed: isLoading ? null : onPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: AuthPalette.electric600,
            foregroundColor: AuthPalette.white,
            disabledBackgroundColor: AuthPalette.gray200,
            disabledForegroundColor: AuthPalette.gray400,
            elevation: 0,
            shape: RoundedRectangleBorder(borderRadius: radius),
            textStyle: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          child: isLoading
              ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.2,
                    color: AuthPalette.white,
                  ),
                )
              : Text(label),
        ),
      ),
    );
  }
}

/// Kayıt ekranındaki 3 bölmeli şifre güç göstergesi (`PasswordStrengthBar`).
/// Referans: `docs/design/COMPONENTS.md` Bölüm 3.3.
class PasswordStrengthBar extends StatelessWidget {
  const PasswordStrengthBar({super.key, required this.strength});

  final PasswordStrength strength;

  @override
  Widget build(BuildContext context) {
    if (strength == PasswordStrength.empty) {
      return const SizedBox.shrink();
    }

    final (
      int activeBars,
      Color barColor,
      Color textColor,
      String label,
    ) = switch (strength) {
      PasswordStrength.weak => (
        1,
        AuthPalette.error,
        AuthPalette.errorDark,
        'Zayıf şifre',
      ),
      PasswordStrength.medium => (
        2,
        AuthPalette.warning,
        AuthPalette.warningDark,
        'Orta güçte',
      ),
      PasswordStrength.strong => (
        3,
        AuthPalette.success,
        AuthPalette.successDark,
        'Güçlü şifre',
      ),
      PasswordStrength.empty => (
        0,
        AuthPalette.gray200,
        AuthPalette.gray600,
        '',
      ),
    };

    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.sm),
      child: Row(
        children: [
          for (int i = 0; i < 3; i++) ...[
            Expanded(
              child: Container(
                height: 4,
                decoration: BoxDecoration(
                  color: i < activeBars ? barColor : AuthPalette.gray200,
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
            if (i < 2) const SizedBox(width: 6),
          ],
          const SizedBox(width: 10),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: textColor,
            ),
          ),
        ],
      ),
    );
  }
}
