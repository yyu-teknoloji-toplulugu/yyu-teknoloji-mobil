// ============================================================================
// DOSYA: lib/features/auth/presentation/screens/onboarding_screen.dart
// GÖREV: Issue #7 — Onboarding (3 Slaytlık İlk Açılış Tanıtım) Ekranı
// TASARIM REFERANSI: docs/design/CORE-SCREENS.md Bölüm 3
// ============================================================================
//
// ÖĞRENME NOTU (Onboarding Ekranı Nasıl Çalışır?):
// 1. Uygulamayı ilk kez açan kullanıcıya `PageView` ile kaydırılabilir 3 slayt gösterir.
// 2. Üst sağdaki "Atla" butonu 1. ve 2. slaytta görünür, 3. slaytta gizlenir.
// 3. Alt sayfa göstergesinde (`AnimatedContainer`) aktif nokta `24x8px` elektrik mavisi
//    pill şeklindedir, pasif noktalar `8x8px` dairedir (`200ms` yumuşak geçiş).
// 4. "Atla" veya 3. slayttaki "Başla" butonuna basıldığında `hasSeenOnboarding = true`
//    kaydedilir ve kullanıcı `/login` ekranına yönlendirilir.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/router/route_names.dart';
import '../../../../core/theme/app_spacing.dart';
import '../providers/auth_controller.dart';
import '../widgets/auth_widgets.dart';

class _OnboardingSlideData {
  const _OnboardingSlideData({
    required this.badgeLabel,
    required this.badgeBackground,
    required this.badgeForeground,
    required this.title,
    required this.description,
    required this.primaryIcon,
    required this.secondaryIcon,
    required this.accentColor,
  });

  final String badgeLabel;
  final Color badgeBackground;
  final Color badgeForeground;
  final String title;
  final String description;
  final IconData primaryIcon;
  final IconData secondaryIcon;
  final Color accentColor;
}

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  /// Ortak `route_names.dart` dosyasında çakışma yaratmamak için rota sabiti.
  static const String routePath = '/onboarding';

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  // CORE-SCREENS.md Bölüm 3 tablosundaki 3 slaytın birebir içerikleri
  static const List<_OnboardingSlideData> _slides = [
    _OnboardingSlideData(
      badgeLabel: 'ETKİNLİK & QR BİLET',
      badgeBackground: AuthPalette.turquoise100,
      badgeForeground: AuthPalette.turquoise700,
      title: 'Tek Tıkla Katıl, QR Biletinle Giriş Yap',
      description: 'Hackathon, eğitim ve buluşmalara anında başvur; kriptografik QR biletini etkinlik kapısında hızlıca okut.',
      primaryIcon: Icons.qr_code_2_rounded,
      secondaryIcon: Icons.confirmation_number_outlined,
      accentColor: AuthPalette.turquoise500,
    ),
    _OnboardingSlideData(
      badgeLabel: 'BLOG & TEKNİK MAKALELER',
      badgeBackground: AuthPalette.electric100,
      badgeForeground: AuthPalette.electric600,
      title: 'Kampüsten Teknoloji ve Yazılım İçerikleri',
      description: 'Topluluk yazarlarının hazırladığı güncel teknik makaleleri, rehberleri ve duyuruları kategorilere göre keşfet.',
      primaryIcon: Icons.article_outlined,
      secondaryIcon: Icons.code_rounded,
      accentColor: AuthPalette.electric600,
    ),
    _OnboardingSlideData(
      badgeLabel: 'ANLIK BİLDİRİMLER & PROFİL',
      badgeBackground: AuthPalette.navy100,
      badgeForeground: AuthPalette.navy900,
      title: 'Hiçbir Fırsatı Kaçırma',
      description: 'Yeni etkinlikler, başvuru sonuçları ve duyurular anında cebine gelsin; dijital üye kartın her zaman yanında olsun.',
      primaryIcon: Icons.notifications_active_outlined,
      secondaryIcon: Icons.badge_outlined,
      accentColor: AuthPalette.navy900,
    ),
  ];

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _finishOnboarding() async {
    await ref.read(authControllerProvider.notifier).completeOnboarding();
    if (mounted) {
      context.go(RouteNames.login);
    }
  }

  void _handleNextOrStart() {
    if (_currentPage < _slides.length - 1) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOutCubic,
      );
    } else {
      _finishOnboarding();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLastSlide = _currentPage == _slides.length - 1;

    return Scaffold(
      backgroundColor: AuthPalette.gray50,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: Column(
              children: [
                // 1. Üst Bar (56px, paddingX 20px): Solda wordmark, sağda "Atla"
                SizedBox(
                  height: 56,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Row(
                      children: [
                        const Expanded(child: BrandWordmark.authLight()),
                        if (!isLastSlide)
                          TextButton(
                            key: const Key('onboarding_skip_button'),
                            onPressed: _finishOnboarding,
                            style: TextButton.styleFrom(
                              foregroundColor: AuthPalette.gray600,
                              textStyle: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            child: const Text('Atla'),
                          ),
                      ],
                    ),
                  ),
                ),

                // 2. Kaydırılabilir 3 Slayt Alanı
                Expanded(
                  child: PageView.builder(
                    controller: _pageController,
                    itemCount: _slides.length,
                    onPageChanged: (index) {
                      setState(() {
                        _currentPage = index;
                      });
                    },
                    itemBuilder: (context, index) {
                      final slide = _slides[index];
                      return SingleChildScrollView(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 12,
                        ),
                        child: Column(
                          children: [
                            // Modern UI Önizleme Kartı (radius 24px, beyaz zemin, 1px #DCE3EE)
                            _SlidePreviewCard(slide: slide),
                            const SizedBox(height: AppSpacing.lg),

                            // Üst Kategori Rozeti
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: slide.badgeBackground,
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                slide.badgeLabel,
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: slide.badgeForeground,
                                  letterSpacing: 0.8,
                                ),
                              ),
                            ),
                            const SizedBox(height: 14),

                            // Başlık (headlineLarge: 26px Bold, #0B1F3A)
                            Text(
                              slide.title,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 26,
                                fontWeight: FontWeight.w700,
                                color: AuthPalette.navy900,
                                height: 1.28,
                                letterSpacing: -0.4,
                              ),
                            ),
                            const SizedBox(height: 10),

                            // Açıklama (bodyLarge: 16px, #4E5D75)
                            Text(
                              slide.description,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 15.5,
                                color: AuthPalette.gray600,
                                height: 1.48,
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),

                // 3. Alt Sayfa Göstergesi (Aktif 24x8px #1D5EFF, Pasif 8x8px #C2CDDD) + CTA Butonu
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(_slides.length, (index) {
                          final isActive = index == _currentPage;
                          return AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            margin: const EdgeInsets.symmetric(horizontal: 3),
                            width: isActive ? 24 : 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: isActive
                                  ? AuthPalette.electric600
                                  : AuthPalette.gray300,
                              borderRadius: BorderRadius.circular(999),
                            ),
                          );
                        }),
                      ),
                      const SizedBox(height: 20),
                      AuthPrimaryButton(
                        buttonKey: const Key('onboarding_cta_button'),
                        label: isLastSlide ? 'Başla' : 'Devam Et',
                        isLoading: false,
                        onPressed: _handleNextOrStart,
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

class _SlidePreviewCard extends StatelessWidget {
  const _SlidePreviewCard({required this.slide});

  final _OnboardingSlideData slide;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 240,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AuthPalette.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AuthPalette.gray200),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Arka plan yumuşak vurgu halkası
          Container(
            width: 148,
            height: 148,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: slide.badgeBackground.withValues(alpha: 0.7),
            ),
          ),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 76,
                height: 76,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [AuthPalette.navy900, AuthPalette.electric600],
                  ),
                ),
                child: Icon(
                  slide.primaryIcon,
                  size: 38,
                  color: AuthPalette.white,
                ),
              ),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: AuthPalette.gray50,
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: AuthPalette.gray200),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      slide.secondaryIcon,
                      size: 15,
                      color: slide.accentColor,
                    ),
                    const SizedBox(width: 6),
                    const Text(
                      'YYÜ Teknoloji Mobil',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AuthPalette.navy900,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
