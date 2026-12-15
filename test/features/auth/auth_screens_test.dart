// ============================================================================
// DOSYA: test/features/auth/auth_screens_test.dart
// GÖREV: Issue #7 — Auth Doğrulama, Onboarding, Oturum Yönlendirme ve Widget Testleri
// ============================================================================

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yyu_teknoloji_mobil/core/router/route_names.dart';
import 'package:yyu_teknoloji_mobil/features/auth/data/auth_repository_impl.dart';
import 'package:yyu_teknoloji_mobil/features/auth/data/secure_auth_token_storage.dart';
import 'package:yyu_teknoloji_mobil/features/auth/domain/auth_repository.dart';
import 'package:yyu_teknoloji_mobil/features/auth/domain/auth_validators.dart';
import 'package:yyu_teknoloji_mobil/features/auth/presentation/screens/login_screen.dart';
import 'package:yyu_teknoloji_mobil/features/auth/presentation/screens/onboarding_screen.dart';
import 'package:yyu_teknoloji_mobil/features/auth/presentation/screens/register_screen.dart';
import 'package:yyu_teknoloji_mobil/features/auth/presentation/screens/splash_screen.dart';

/// Test ortamında gerçek işletim sistemi Keystore/Keychain'i olmadığı için
/// aynı `AuthTokenStorage` sözleşmesini bellekte (RAM) taklit eden sahte kasa.
class InMemoryAuthTokenStorage implements AuthTokenStorage {
  InMemoryAuthTokenStorage({
    this.accessToken,
    this.refreshToken,
    this.seenOnboarding = true,
  });

  String? accessToken;
  String? refreshToken;
  bool seenOnboarding;

  @override
  Future<void> saveTokens(AuthTokens tokens) async {
    accessToken = tokens.accessToken;
    refreshToken = tokens.refreshToken;
  }

  @override
  Future<String?> readAccessToken() async => accessToken;

  @override
  Future<bool> hasActiveSession() async {
    return (accessToken != null && accessToken!.isNotEmpty) ||
        (refreshToken != null && refreshToken!.isNotEmpty);
  }

  @override
  Future<bool> hasSeenOnboarding() async => seenOnboarding;

  @override
  Future<void> markOnboardingSeen() async {
    seenOnboarding = true;
  }

  @override
  Future<void> clearTokens() async {
    accessToken = null;
    refreshToken = null;
  }
}

/// Testler için hafif GoRouter sarmalayıcısı.
Widget _buildTestApp({
  required String initialLocation,
  required InMemoryAuthTokenStorage storage,
}) {
  final router = GoRouter(
    initialLocation: initialLocation,
    routes: [
      GoRoute(
        path: RouteNames.splash,
        builder: (context, state) =>
            const SplashScreen(minDisplayDuration: Duration.zero),
      ),
      GoRoute(
        path: OnboardingScreen.routePath,
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: RouteNames.login,
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: RouteNames.register,
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: RouteNames.home,
        builder: (context, state) =>
            const Scaffold(body: Center(child: Text('HOME_SCREEN'))),
      ),
    ],
  );

  return ProviderScope(
    overrides: [
      authTokenStorageProvider.overrideWithValue(storage),
      authRepositoryProvider.overrideWithValue(
        MockAuthRepository(simulatedDelay: Duration.zero),
      ),
    ],
    child: MaterialApp.router(routerConfig: router),
  );
}

void main() {
  group('AuthValidators birim testleri', () {
    test('e-posta kuralları doğru çalışır', () {
      expect(AuthValidators.email(''), isNotNull);
      expect(AuthValidators.email('hatali-eposta'), isNotNull);
      expect(AuthValidators.email('  ahmet@yyu.edu.tr  '), isNull);
    });

    test('giriş ve kayıt parola kuralları doğru çalışır', () {
      expect(AuthValidators.loginPassword('1234567'), isNotNull);
      expect(AuthValidators.loginPassword('12345678'), isNull);

      expect(AuthValidators.registerPassword('kisa1'), isNotNull);
      expect(AuthValidators.registerPassword('sadeceharfler'), isNotNull);
      expect(AuthValidators.registerPassword('12345678'), isNotNull);
      expect(AuthValidators.registerPassword('Guclu123'), isNull);
    });

    test('parola gücü seviyeleri doğru hesaplanır', () {
      expect(
        AuthValidators.evaluatePasswordStrength(''),
        PasswordStrength.empty,
      );
      expect(
        AuthValidators.evaluatePasswordStrength('abc12'),
        PasswordStrength.weak,
      );
      expect(
        AuthValidators.evaluatePasswordStrength('ahmet123'),
        PasswordStrength.medium,
      );
      expect(
        AuthValidators.evaluatePasswordStrength('Ahmet123!'),
        PasswordStrength.strong,
      );
    });

    test('ad soyad ve parola tekrarı kuralları doğru çalışır', () {
      expect(AuthValidators.fullName('Ahmet Can Doğmaz'), isNull);
      expect(AuthValidators.fullName('A1'), isNotNull);
      expect(AuthValidators.confirmPassword('Abc12345', 'Abc12345'), isNull);
      expect(AuthValidators.confirmPassword('Abc12345', 'Farkli12'), isNotNull);
    });
  });

  group('Splash, Onboarding, Login ve Register widget testleri', () {
    testWidgets(
      'Splash: ilk açılışta Onboarding ekranına gider ve 3 slayt sonunda Logine yönlendirir',
      (tester) async {
        tester.view.physicalSize = const Size(430, 932);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        final storage = InMemoryAuthTokenStorage(seenOnboarding: false);
        await tester.pumpWidget(
          _buildTestApp(initialLocation: RouteNames.splash, storage: storage),
        );
        await tester.pumpAndSettle();

        // 1. Slayt
        expect(
          find.text('Tek Tıkla Katıl, QR Biletinle Giriş Yap'),
          findsOneWidget,
        );
        expect(find.text('Atla'), findsOneWidget);
        await tester.tap(find.byKey(const Key('onboarding_cta_button')));
        await tester.pumpAndSettle();

        // 2. Slayt
        expect(
          find.text('Kampüsten Teknoloji ve Yazılım İçerikleri'),
          findsOneWidget,
        );
        await tester.tap(find.byKey(const Key('onboarding_cta_button')));
        await tester.pumpAndSettle();

        // 3. Slayt: "Atla" gizlenmeli, buton "Başla" olmalı
        expect(find.text('Hiçbir Fırsatı Kaçırma'), findsOneWidget);
        expect(find.text('Atla'), findsNothing);
        expect(find.text('Başla'), findsOneWidget);

        await tester.tap(find.byKey(const Key('onboarding_cta_button')));
        await tester.pumpAndSettle();

        expect(storage.seenOnboarding, isTrue);
        expect(find.text('Tekrar Hoş Geldin'), findsOneWidget);
      },
    );

    testWidgets(
      'Splash: onboarding görüldüyse ve token yoksa Login ekranına yönlendirir',
      (tester) async {
        final storage = InMemoryAuthTokenStorage(seenOnboarding: true);
        await tester.pumpWidget(
          _buildTestApp(initialLocation: RouteNames.splash, storage: storage),
        );
        await tester.pumpAndSettle();

        expect(find.text('Tekrar Hoş Geldin'), findsOneWidget);
      },
    );

    testWidgets(
      'Splash: geçerli token varsa doğrudan Home ekranına yönlendirir',
      (tester) async {
        final storage = InMemoryAuthTokenStorage(
          accessToken: 'existing.jwt.token',
        );
        await tester.pumpWidget(
          _buildTestApp(initialLocation: RouteNames.splash, storage: storage),
        );
        await tester.pumpAndSettle();

        expect(find.text('HOME_SCREEN'), findsOneWidget);
      },
    );

    testWidgets('Login: boş gönderimde istemci doğrulama hatalarını gösterir', (
      tester,
    ) async {
      final storage = InMemoryAuthTokenStorage();
      await tester.pumpWidget(
        _buildTestApp(initialLocation: RouteNames.login, storage: storage),
      );

      await tester.tap(find.byKey(const Key('login_submit_button')));
      await tester.pump();

      expect(
        find.text('Lütfen geçerli bir e-posta adresi girin.'),
        findsOneWidget,
      );
      expect(
        find.text('Parolanız en az 8 karakter olmalıdır.'),
        findsOneWidget,
      );
      expect(storage.accessToken, isNull);
    });

    testWidgets(
      'Login: hatalı parolada güvenli hata bannerı açılır ve token saklanmaz',
      (tester) async {
        final storage = InMemoryAuthTokenStorage();
        await tester.pumpWidget(
          _buildTestApp(initialLocation: RouteNames.login, storage: storage),
        );

        await tester.enterText(
          find.byKey(const Key('login_email_field')),
          'ahmet@yyu.edu.tr',
        );
        await tester.enterText(
          find.byKey(const Key('login_password_field')),
          'WrongPass123',
        );
        await tester.tap(find.byKey(const Key('login_submit_button')));
        await tester.pumpAndSettle();

        expect(find.byKey(const Key('login_error_banner')), findsOneWidget);
        expect(
          find.text('E-posta veya parola hatalı. Bilgilerinizi kontrol edin.'),
          findsOneWidget,
        );
        expect(storage.accessToken, isNull);
      },
    );

    testWidgets('Login: başarılı girişte token kaydedilir ve Home açılır', (
      tester,
    ) async {
      final storage = InMemoryAuthTokenStorage();
      await tester.pumpWidget(
        _buildTestApp(initialLocation: RouteNames.login, storage: storage),
      );

      await tester.enterText(
        find.byKey(const Key('login_email_field')),
        'ahmet@yyu.edu.tr',
      );
      await tester.enterText(
        find.byKey(const Key('login_password_field')),
        'Guclu123',
      );
      await tester.tap(find.byKey(const Key('login_submit_button')));
      await tester.pumpAndSettle();

      expect(storage.accessToken, 'mock.access.jwt.token');
      expect(storage.refreshToken, 'mock.refresh.jwt.token');
      expect(find.text('HOME_SCREEN'), findsOneWidget);
    });

    testWidgets(
      'Register: KVKK onayı işaretlenmeden kayıt yapmaz, işaretlenince kaydeder',
      (tester) async {
        tester.view.physicalSize = const Size(430, 1100);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        final storage = InMemoryAuthTokenStorage();
        await tester.pumpWidget(
          _buildTestApp(initialLocation: RouteNames.register, storage: storage),
        );

        await tester.enterText(
          find.byKey(const Key('register_name_field')),
          'Ahmet Can Doğmaz',
        );
        await tester.enterText(
          find.byKey(const Key('register_email_field')),
          'ahmetcan@yyu.edu.tr',
        );
        await tester.enterText(
          find.byKey(const Key('register_password_field')),
          'Ahmet123!',
        );
        await tester.enterText(
          find.byKey(const Key('register_confirm_field')),
          'Ahmet123!',
        );
        await tester.pump();

        expect(find.text('Güçlü şifre'), findsOneWidget);

        await tester.tap(find.byKey(const Key('register_submit_button')));
        await tester.pump();

        expect(
          find.text('Devam etmek için aydınlatma metnini onaylamalısınız.'),
          findsOneWidget,
        );
        expect(storage.accessToken, isNull);

        await tester.tap(find.byKey(const Key('register_terms_checkbox')));
        await tester.pump();
        await tester.tap(find.byKey(const Key('register_submit_button')));
        await tester.pumpAndSettle();

        expect(storage.accessToken, 'mock.access.jwt.token');
        expect(find.text('HOME_SCREEN'), findsOneWidget);
      },
    );
  });
}
