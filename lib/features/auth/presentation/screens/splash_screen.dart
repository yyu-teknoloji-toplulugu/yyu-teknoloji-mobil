// ============================================================================
// DOSYA: lib/features/auth/presentation/screens/splash_screen.dart
// GÖREV: Issue #7 — Splash (Açılış ve Oturum / Onboarding Yönlendirme) Ekranı
// TASARIM REFERANSI: docs/design/CORE-SCREENS.md Bölüm 1 & 2
// ============================================================================
//
// ÖĞRENME NOTU (Splash Ekranı Ne Yapar?):
// 1. Kullanıcıyı kurumsal lacivert arka plan ve tipografik marka (`BrandWordmark.heroDark`)
//    ile karşılar.
// 2. Arka planda şifreli kasada (`flutter_secure_storage`) kayıtlı oturum token'ı
//    ve ilk açılış (`hasSeenOnboarding`) durumunu kontrol eder.
// 3. Ekranın titrememesi için en az 1200ms bekler, ardından:
//      - Geçerli JWT token VARSA          -> `/home` (Ana Akış)
//      - Token YOK ve ilk açılışsa        -> `/onboarding` (3 Slayt Tanıtım)
//      - Token YOK ve tanıtım görüldüyse  -> `/login` (Giriş Yap)

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/router/route_names.dart';
import '../../../../core/theme/app_spacing.dart';
import '../providers/auth_controller.dart';
import '../widgets/auth_widgets.dart';
import 'onboarding_screen.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({
    super.key,
    this.minDisplayDuration = const Duration(milliseconds: 1200),
  });

  /// Titremeyi önlemek için minimum gösterim süresi (CORE-SCREENS.md: 1200ms).
  /// Widget testlerinde hızlı çalışması için `Duration.zero` verilebilir.
  final Duration minDisplayDuration;

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _checkSessionAndRedirect();
  }

  Future<void> _checkSessionAndRedirect() async {
    final controller = ref.read(authControllerProvider.notifier);

    final destinationFuture = controller.resolveSplashDestination();
    await Future<void>.delayed(widget.minDisplayDuration);
    final destination = await destinationFuture;

    // `mounted` kontrolü: Bekleme sırasında ekran kapandıysa yönlendirme yapma.
    if (!mounted) return;

    final targetRoute = switch (destination) {
      SplashDestination.home => RouteNames.home,
      SplashDestination.onboarding => OnboardingScreen.routePath,
      SplashDestination.login => RouteNames.login,
    };
    context.go(targetRoute);
  }

  @override
  Widget build(BuildContext context) {
    // CORE-SCREENS.md Bölüm 2: Koyu lacivert zeminde açık renkli (Light) sistem durum çubuğu ikonları
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        body: DecoratedBox(
          // CORE-SCREENS.md: gradient.brandHero (#071426 -> #0B1F3A -> #132E54)
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                AuthPalette.navy950,
                AuthPalette.navy900,
                AuthPalette.navy800,
              ],
              stops: [0.0, 0.55, 1.0],
            ),
          ),
          child: Stack(
            fit: StackFit.expand,
            children: [
              // Sağ üst hafif elektrik mavisi radyal parıltı (%16 opaklık)
              Positioned(
                top: -120,
                right: -100,
                child: IgnorePointer(
                  child: Container(
                    width: 320,
                    height: 320,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          AuthPalette.electric600.withValues(alpha: 0.16),
                          AuthPalette.electric600.withValues(alpha: 0),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              // Sol alt hafif turkuaz radyal parıltı (%12 opaklık)
              Positioned(
                bottom: -120,
                left: -100,
                child: IgnorePointer(
                  child: Container(
                    width: 300,
                    height: 300,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(
                        colors: [
                          AuthPalette.turquoise500.withValues(alpha: 0.12),
                          AuthPalette.turquoise500.withValues(alpha: 0),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              // Ana içerik
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    children: [
                      const Spacer(),
                      const BrandWordmark.heroDark(),
                      const SizedBox(height: AppSpacing.md),
                      const Text(
                        'Kampüsün Teknoloji Ekosistemi',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w400,
                          color: AuthPalette.gray300,
                        ),
                      ),
                      const Spacer(),
                      // Alt safe area'dan yukarıda 24px ince spinner + durum metni + sürüm
                      const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          color: AuthPalette.turquoise400,
                        ),
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Oturum kontrol ediliyor...',
                        style: TextStyle(
                          fontSize: 12,
                          color: AuthPalette.gray400,
                        ),
                      ),
                      const SizedBox(height: 20),
                      const Text(
                        'v1.0.0',
                        style: TextStyle(
                          fontSize: 11,
                          color: AuthPalette.gray600,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
