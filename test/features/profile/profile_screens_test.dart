// ============================================================================
// DOSYA: test/features/profile/profile_screens_test.dart
// GÖREV: Issue #8 — Üye Profili, Katılım Geçmişi ve Kriptografik QR Kart Testleri
// ============================================================================

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yyu_teknoloji_mobil/core/router/route_names.dart';
import 'package:yyu_teknoloji_mobil/features/profile/data/profile_repository_impl.dart';
import 'package:yyu_teknoloji_mobil/features/profile/domain/member_profile.dart';
import 'package:yyu_teknoloji_mobil/features/profile/presentation/screens/member_qr_card_screen.dart';
import 'package:yyu_teknoloji_mobil/features/profile/presentation/screens/profile_screen.dart';
import 'package:yyu_teknoloji_mobil/features/profile/presentation/widgets/qr_code_view.dart';

/// Testlerde kullanılan sahte profil deposu (oturum temizleme ve hata durumunu izler).
class FakeProfileRepository implements ProfileRepository {
  FakeProfileRepository(this._profile, {this.errorToThrow});

  final MemberProfile _profile;
  final ProfileException? errorToThrow;
  bool sessionCleared = false;

  @override
  Future<MemberProfile> fetchMemberProfile() async {
    if (errorToThrow != null) {
      throw errorToThrow!;
    }
    return _profile;
  }

  @override
  Future<void> clearSessionTokens() async {
    sessionCleared = true;
  }
}

MemberProfile _sampleProfile({
  String qrToken = 'YYU-MBR:7f9c2e4a8b1d6f30e5a9c4b2d8e17a63f0c59b4e2d1a8f9c',
}) {
  return MemberProfile(
    id: 'usr_mock_1',
    fullName: 'Ahmet Can Doğmaz',
    email: 'ahmetcan@yyu.edu.tr',
    department: 'Bilgisayar Mühendisliği',
    gradeLabel: '1. Sınıf',
    studentNumber: '20261042',
    roleLabel: 'Aktif Üye',
    committee: 'Yazılım & Mobil Geliştirme Komitesi',
    memberSince: 'Üyelik: 2026',
    membershipCode: 'YYU-TEK-2026-042',
    memberQrToken: qrToken,
    isActive: true,
    attendances: const [
      EventAttendanceItem(
        registrationId: 'reg_1',
        eventId: 'evt_1',
        eventTitle: 'Flutter ile Mobil Uygulama Geliştirme',
        dateLabel: '18 Mayıs 2026',
        location: 'Mühendislik B101',
        status: AttendanceStatus.registered,
      ),
      EventAttendanceItem(
        registrationId: 'reg_2',
        eventId: 'evt_2',
        eventTitle: 'Siber Güvenlik ve Güvenli Kodlama 101',
        dateLabel: '04 Nisan 2026',
        location: 'Kültür Merkezi',
        status: AttendanceStatus.attended,
      ),
    ],
  );
}

Widget _buildProfileTestApp(FakeProfileRepository repo) {
  final router = GoRouter(
    initialLocation: RouteNames.profile,
    routes: [
      GoRoute(
        path: RouteNames.profile,
        builder: (context, state) => const ProfileScreen(),
      ),
      GoRoute(
        path: ProfileScreen.qrCardRoutePath,
        builder: (context, state) => const MemberQrCardScreen(),
      ),
      GoRoute(
        path: RouteNames.login,
        builder: (context, state) =>
            const Scaffold(body: Center(child: Text('LOGIN_ROUTE'))),
      ),
      GoRoute(
        path: RouteNames.events,
        builder: (context, state) =>
            const Scaffold(body: Center(child: Text('EVENTS_ROUTE'))),
      ),
      GoRoute(
        path: RouteNames.notifications,
        builder: (context, state) =>
            const Scaffold(body: Center(child: Text('NOTIFICATIONS_ROUTE'))),
      ),
    ],
  );

  return ProviderScope(
    overrides: [profileRepositoryProvider.overrideWithValue(repo)],
    child: MaterialApp.router(routerConfig: router),
  );
}

void main() {
  group('QrTokenSecurity ve ISO QR üretici birim testleri', () {
    test('sıralı veya tahmin edilebilir user_id değerlerini reddeder', () {
      expect(QrTokenSecurity.isValidCryptographicToken(''), isFalse);
      expect(QrTokenSecurity.isValidCryptographicToken('42'), isFalse);
      expect(QrTokenSecurity.isValidCryptographicToken('20261042'), isFalse);
      expect(QrTokenSecurity.isValidCryptographicToken('usr_1'), isFalse);
      expect(QrTokenSecurity.isValidCryptographicToken('user_999'), isFalse);
    });

    test('sunucu üretimi kriptografik qr_token değerini kabul eder', () {
      const validToken =
          'YYU-MBR:7f9c2e4a8b1d6f30e5a9c4b2d8e17a63f0c59b4e2d1a8f9c';
      expect(QrTokenSecurity.isValidCryptographicToken(validToken), isTrue);
      expect(QrTokenSecurity.formatMaskedCode(validToken), 'YYU-••••-8F9C');
    });

    test('IsoQrMatrixGenerator ISO/IEC 18004 finder ve format bitlerini doğru yerleştirir', () {
      final matrix = IsoQrMatrixGenerator.encode(
        'YYU-MBR:7f9c2e4a8b1d6f30e5a9c4b2d8e17a63f0c59b4e2d1a8f9c',
      );
      final size = matrix.length;
      expect(size, 33); // Version 4 -> 33x33
      expect(matrix.first.length, 33);

      // Sol üst, sağ üst ve sol alt finder köşe modülleri koyu (true) olmalı
      expect(matrix[0][0], isTrue);
      expect(matrix[0][size - 1], isTrue);
      expect(matrix[size - 1][0], isTrue);

      // Format sabiti 0x77C4 (Level L + Mask 0): LSB bit(0)=false, MSB bit(14)=true
      // Her iki kopya da simetrik ve birebir aynı olmalı:
      expect(matrix[0][8], isFalse); // Copy 1 LSB
      expect(matrix[8][size - 1], isFalse); // Copy 2 LSB
      expect(matrix[8][0], isTrue); // Copy 1 MSB
      expect(matrix[size - 1][8], isTrue); // Copy 2 MSB
    });
  });

  group('ProfileScreen ve MemberQrCardScreen widget testleri', () {
    testWidgets(
      'üye bilgileri, katılım geçmişi ve tam ekran QR kart geçişi çalışır',
      (tester) async {
        tester.view.physicalSize = const Size(430, 1800);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        final profile = _sampleProfile();
        final repo = FakeProfileRepository(profile);

        await tester.pumpWidget(_buildProfileTestApp(repo));
        await tester.pumpAndSettle();

        expect(find.text('AD'), findsOneWidget);
        expect(find.text('Ahmet Can Doğmaz'), findsAtLeastNWidgets(1));
        expect(
          find.text('Flutter ile Mobil Uygulama Geliştirme'),
          findsOneWidget,
        );
        expect(
          find.text('Siber Güvenlik ve Güvenli Kodlama 101'),
          findsOneWidget,
        );

        await tester.tap(find.byKey(const Key('profile_digital_qr_card')));
        await tester.pumpAndSettle();

        expect(find.text('Dijital Üye Kimlik Kartı'), findsOneWidget);
        expect(
          find.byKey(const Key('fullscreen_qr_container')),
          findsOneWidget,
        );
        expect(find.text('YYU-••••-8F9C'), findsOneWidget);
        // Güvenlik: Ham kriptografik token ekranda açık metin olarak basılmamalı
        expect(find.text(profile.memberQrToken), findsNothing);
      },
    );

    testWidgets(
      'güvensiz sıralı ID verilirse QR çizmez ve güvenlik uyarısı verir',
      (tester) async {
        final insecureRepo = FakeProfileRepository(
          _sampleProfile(qrToken: '12345'),
        );

        await tester.pumpWidget(_buildProfileTestApp(insecureRepo));
        await tester.pumpAndSettle();

        expect(find.text('Geçersiz QR Anahtarı'), findsOneWidget);
      },
    );

    testWidgets('401 oturum sona erme hatasında Giriş ekranına yönlendirir', (
      tester,
    ) async {
      final unauthorizedRepo = FakeProfileRepository(
        _sampleProfile(),
        errorToThrow: const ProfileException(
          'Oturumunuz sona erdi. Lütfen tekrar giriş yapın.',
          isUnauthorized: true,
        ),
      );

      await tester.pumpWidget(_buildProfileTestApp(unauthorizedRepo));
      await tester.pumpAndSettle();

      expect(
        find.text('Oturumunuz sona erdi. Lütfen tekrar giriş yapın.'),
        findsOneWidget,
      );
      await tester.tap(find.text('Tekrar Dene'));
      await tester.pumpAndSettle();

      expect(find.text('LOGIN_ROUTE'), findsOneWidget);
    });

    testWidgets(
      'Oturumu Kapat onaylandığında tokenları siler ve Logine gider',
      (tester) async {
        tester.view.physicalSize = const Size(430, 1400);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        final repo = FakeProfileRepository(_sampleProfile());

        await tester.pumpWidget(_buildProfileTestApp(repo));
        await tester.pumpAndSettle();

        await tester.dragUntilVisible(
          find.byKey(const Key('profile_logout_tile')),
          find.byType(ListView),
          const Offset(0, -250),
        );
        await tester.tap(find.byKey(const Key('profile_logout_tile')));
        await tester.pumpAndSettle();

        await tester.tap(find.byKey(const Key('confirm_logout_button')));
        await tester.pumpAndSettle();

        expect(repo.sessionCleared, isTrue);
        expect(find.text('LOGIN_ROUTE'), findsOneWidget);
      },
    );
  });
}
