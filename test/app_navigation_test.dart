import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:yyu_teknoloji_mobil/app.dart';

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  testWidgets('Ana akis, etkinlik kayit modali ve QR bilet akisi calisir', (
    tester,
  ) async {
    await tester.pumpWidget(const ProviderScope(child: YyuTeknolojiApp()));
    await tester.pumpAndSettle();

    // 1. Ana Akis & duyuru slider gorunur
    expect(find.text('YYÜ TEKNOLOJİ'), findsOneWidget);
    expect(find.text('Yaklaşan Etkinlikler'), findsOneWidget);

    // 2. Etkinlikler sekmesine gec ve acik bir etkinlige tikla
    await tester.tap(find.text('Etkinlikler'));
    await tester.pumpAndSettle();

    final flutterEventFinder = find.text(
      'Flutter & Riverpod ile Modern Mobil Mimari',
    );
    expect(flutterEventFinder, findsOneWidget);
    await tester.tap(flutterEventFinder);
    await tester.pumpAndSettle();

    // 3. Etkinlik Detay sayfasinda Tek Tikla Kayit Ol -> Modal acilir
    expect(find.text('Tek Tıkla Kayıt Ol'), findsOneWidget);
    await tester.tap(find.text('Tek Tıkla Kayıt Ol'));
    await tester.pumpAndSettle();

    expect(find.text('Tek Tıkla Kayıt Onayı'), findsOneWidget);
    await tester.tap(find.text('Kaydı Onayla ve QR Bilet Oluştur'));
    await tester.pump(const Duration(milliseconds: 550));
    await tester.pumpAndSettle();

    expect(find.text('Kaydın Başarıyla Tamamlandı!'), findsOneWidget);

    // 4. QR Bilet ekranina gec ve Kayitli -> Katildi gecisini test et
    await tester.tap(find.text('QR Biletimi Görüntüle'));
    await tester.pumpAndSettle();

    expect(find.text('Etkinlik QR Bileti'), findsOneWidget);
    expect(find.text('Kayıtlı'), findsOneWidget);

    final simulateCheckInFinder = find.text(
      'Demo: Kapıda QR Okutmasını Simüle Et ("Katıldı")',
    );
    await tester.scrollUntilVisible(
      simulateCheckInFinder,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(simulateCheckInFinder);
    await tester.pumpAndSettle();
    expect(find.text('Katıldı'), findsOneWidget);
  });

  testWidgets(
    'Blog arama/filtreleme, bildirim merkezi ve profil QR karti calisir',
    (tester) async {
      await tester.pumpWidget(const ProviderScope(child: YyuTeknolojiApp()));
      await tester.pumpAndSettle();

      // Blog sekmesine gec ve arama yap
      await tester.tap(find.text('Blog/Makaleler'));
      await tester.pumpAndSettle();

      expect(find.text('Blog & Haberler'), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'JWT');
      await tester.pumpAndSettle();

      final jwtArticle = find.text(
        'Mobil Uygulamalarda JWT Oturum ve Kriptografik QR Güvenliği',
      );
      expect(jwtArticle, findsOneWidget);
      await tester.tap(jwtArticle);
      await tester.pumpAndSettle();

      expect(find.text('Tokenlar Neden Düz Metin Depolanmaz?'), findsOneWidget);
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();

      // Profil sekmesine gec, Dijital QR Kimlik Karti ve tam ekran gorunumunu dogrula
      await tester.tap(find.text('Profil'));
      await tester.pumpAndSettle();

      expect(find.text('Zeynep Karahan'), findsWidgets);
      expect(find.text('Dijital QR Üye Kimlik Kartı'), findsOneWidget);

      final expandQrFinder = find.text(
        'Tam ekran yüksek kontrastlı QR kimlik için dokun',
      );
      await tester.scrollUntilVisible(
        expandQrFinder,
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.pumpAndSettle();
      await tester.tap(expandQrFinder);
      await tester.pumpAndSettle();

      expect(find.text('Dijital Üye Kimlik Kartı'), findsOneWidget);
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();

      // Bildirim Merkezi butonuna tikla ve Tumunu Oku test et
      await tester.tap(find.byIcon(Icons.notifications_outlined).first);
      await tester.pumpAndSettle();

      expect(find.text('Bildirim Merkezi'), findsOneWidget);
      expect(find.text('Tümünü Oku'), findsOneWidget);
      await tester.tap(find.text('Tümünü Oku'));
      await tester.pumpAndSettle();
      expect(find.text('Tümünü Oku'), findsNothing);
    },
  );
}
