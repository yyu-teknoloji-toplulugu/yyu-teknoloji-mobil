# Flutter Ekibi İçin Tasarım Handoff Rehberi (Issue #4 → #1 & #7)

Bu belge, [`DESIGN-SYSTEM.md`](DESIGN-SYSTEM.md), [`COMPONENTS.md`](COMPONENTS.md), [`NAVIGATION.md`](NAVIGATION.md) ve [`CORE-SCREENS.md`](CORE-SCREENS.md) belgelerindeki tüm görsel değerlerin **Flutter (Material 3)** kod tabanına doğrudan nasıl aktarılacağını gösterir.

> **Klasör Sorumluluk Notu:**
> - **Ömer (`#1`):** `lib/core/theme/` (`app_colors.dart`, `app_spacing.dart`, `app_typography.dart`, `app_theme.dart`) ve `lib/core/router/` (Bottom Navigation `StatefulShellRoute`)
> - **Ahmet Can (`#7`):** `lib/features/auth/` (Splash, Onboarding, Login, Register ekranları ve form doğrulayıcıları)
> - **Ortak Bileşenler:** `lib/shared/widgets/` (`brand_wordmark.dart`, `app_button.dart`, `app_text_field.dart`, `app_card.dart`, `app_status_banner.dart`)

---

## 1. Önerilen `pubspec.yaml` Font & Tema Bağımlılığı

`Inter` yazı tipi için iki yöntemden biri tercih edilebilir:
1. **Hızlı kurulum:** `google_fonts` paketi (`GoogleFonts.interTextTheme(...)`)
2. **Çevrimdışı / üretim önerisi:** `Inter` TTF dosyalarını `assets/fonts/` altına ekleyip `pubspec.yaml` içinde tanımlamak:

```yaml
flutter:
  fonts:
    - family: Inter
      fonts:
        - asset: assets/fonts/Inter-Regular.ttf
          weight: 400
        - asset: assets/fonts/Inter-Medium.ttf
          weight: 500
        - asset: assets/fonts/Inter-SemiBold.ttf
          weight: 600
        - asset: assets/fonts/Inter-Bold.ttf
          weight: 700
        - asset: assets/fonts/Inter-ExtraBold.ttf
          weight: 800
```

---

## 2. `lib/core/theme/app_colors.dart` Referans Şablonu

```dart
import 'package:flutter/material.dart';

abstract final class AppColors {
  // Brand — Kurumsal Lacivert (Navy)
  static const Color navy950 = Color(0xFF071426);
  static const Color navy900 = Color(0xFF0B1F3A);
  static const Color navy800 = Color(0xFF132E54);
  static const Color navy700 = Color(0xFF1E4175);
  static const Color navy100 = Color(0xFFE6EDF7);
  static const Color navy50 = Color(0xFFF2F6FC);

  // Brand — Elektrik Mavisi (Primary CTA & Active)
  static const Color electric700 = Color(0xFF1448CC);
  static const Color electric600 = Color(0xFF1D5EFF);
  static const Color electric500 = Color(0xFF3B76FF);
  static const Color electric100 = Color(0xFFE8F0FF);
  static const Color electric50 = Color(0xFFF3F7FF);

  // Brand — Turkuaz (Secondary Accent)
  static const Color turquoise700 = Color(0xFF008694);
  static const Color turquoise500 = Color(0xFF00B8C9);
  static const Color turquoise400 = Color(0xFF22D3E6);
  static const Color turquoise100 = Color(0xFFE0F9FC);
  static const Color turquoise50 = Color(0xFFF0FCFD);

  // Neutral — Beyaz & Açık Gri Yüzeyler + Metin
  static const Color white = Color(0xFFFFFFFF);
  static const Color gray50 = Color(0xFFF6F8FB);
  static const Color gray100 = Color(0xFFEDF1F7);
  static const Color gray200 = Color(0xFFDCE3EE);
  static const Color gray300 = Color(0xFFC2CDDD);
  static const Color gray400 = Color(0xFF8B99AE);
  static const Color gray600 = Color(0xFF4E5D75);
  static const Color gray900 = Color(0xFF0F172A);

  // Semantic — Durum Renkleri
  static const Color success = Color(0xFF0F9D76);
  static const Color successText = Color(0xFF0B7A5C);
  static const Color successSurface = Color(0xFFE7F8F2);
  static const Color successBorder = Color(0xFFA7E6D1);

  static const Color warning = Color(0xFFD97706);
  static const Color warningText = Color(0xFFB45309);
  static const Color warningSurface = Color(0xFFFEF3C7);
  static const Color warningBorder = Color(0xFFFCD34D);

  static const Color error = Color(0xFFDC2626);
  static const Color errorText = Color(0xFFB91C1C);
  static const Color errorSurface = Color(0xFFFEE2E2);
  static const Color errorBorder = Color(0xFFFCA5A5);

  static const Color info = electric600;
  static const Color infoText = electric700;
  static const Color infoSurface = electric100;
  static const Color infoBorder = Color(0xFFBFDBFE);

  // Gradients
  static const LinearGradient brandHeroGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [navy950, navy900, navy800],
    stops: [0.0, 0.55, 1.0],
  );

  static const LinearGradient brandAccentGradient = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [electric600, turquoise500],
  );
}
```

---

## 3. `lib/core/theme/app_spacing.dart` Referans Şablonu

```dart
import 'package:flutter/material.dart';

abstract final class AppSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;
  static const double xxl = 24;
  static const double xxxl = 32;
  static const double huge = 40;
  static const double minTouchTarget = 48;

  static const EdgeInsets pagePadding = EdgeInsets.symmetric(horizontal: xl);
  static const EdgeInsets cardPadding = EdgeInsets.all(lg);
}

abstract final class AppRadii {
  static const double xs = 6;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;
  static const double xxl = 24;
  static const double full = 9999;

  static const BorderRadius button = BorderRadius.all(Radius.circular(md));
  static const BorderRadius input = BorderRadius.all(Radius.circular(md));
  static const BorderRadius card = BorderRadius.all(Radius.circular(lg));
  static const BorderRadius pill = BorderRadius.all(Radius.circular(full));
}
```

---

## 4. `lib/core/theme/app_theme.dart` (Material 3 `ThemeData` Özeti)

```dart
import 'package:flutter/material.dart';
import 'app_colors.dart';
import 'app_spacing.dart';

abstract final class AppTheme {
  static ThemeData get light {
    const colorScheme = ColorScheme(
      brightness: Brightness.light,
      primary: AppColors.electric600,
      onPrimary: AppColors.white,
      primaryContainer: AppColors.electric100,
      onPrimaryContainer: AppColors.navy900,
      secondary: AppColors.turquoise500,
      onSecondary: AppColors.white,
      secondaryContainer: AppColors.turquoise100,
      onSecondaryContainer: AppColors.turquoise700,
      tertiary: AppColors.navy900,
      onTertiary: AppColors.white,
      error: AppColors.error,
      onError: AppColors.white,
      errorContainer: AppColors.errorSurface,
      onErrorContainer: AppColors.errorText,
      surface: AppColors.white,
      onSurface: AppColors.gray900,
      onSurfaceVariant: AppColors.gray600,
      outline: AppColors.gray200,
      outlineVariant: AppColors.gray100,
      surfaceContainerLowest: AppColors.white,
      surfaceContainerLow: AppColors.gray50,
      surfaceContainer: AppColors.gray100,
    );

    return ThemeData(
      useMaterial3: true,
      fontFamily: 'Inter',
      colorScheme: colorScheme,
      scaffoldBackgroundColor: AppColors.gray50,
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.white,
        foregroundColor: AppColors.navy900,
        elevation: 0,
        scrolledUnderElevation: 0.5,
        centerTitle: false,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.electric600,
          foregroundColor: AppColors.white,
          disabledBackgroundColor: AppColors.gray200,
          disabledForegroundColor: AppColors.gray400,
          minimumSize: const Size.fromHeight(52),
          shape: const RoundedRectangleBorder(borderRadius: AppRadii.button),
          elevation: 0,
          textStyle: const TextStyle(
            fontFamily: 'Inter',
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.navy900,
          backgroundColor: AppColors.white,
          minimumSize: const Size.fromHeight(52),
          side: const BorderSide(color: AppColors.gray200, width: 1.5),
          shape: const RoundedRectangleBorder(borderRadius: AppRadii.button),
          textStyle: const TextStyle(
            fontFamily: 'Inter',
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      inputDecorationTheme: const InputDecorationTheme(
        filled: true,
        fillColor: AppColors.white,
        contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 15),
        hintStyle: TextStyle(color: AppColors.gray400, fontSize: 15),
        border: OutlineInputBorder(
          borderRadius: AppRadii.input,
          borderSide: BorderSide(color: AppColors.gray200),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: AppRadii.input,
          borderSide: BorderSide(color: AppColors.gray200),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: AppRadii.input,
          borderSide: BorderSide(color: AppColors.electric600, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: AppRadii.input,
          borderSide: BorderSide(color: AppColors.error, width: 1.5),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: AppRadii.input,
          borderSide: BorderSide(color: AppColors.error, width: 1.5),
        ),
      ),
      cardTheme: const CardThemeData(
        color: AppColors.white,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadii.card,
          side: BorderSide(color: AppColors.gray200),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: 68,
        backgroundColor: AppColors.white,
        indicatorColor: AppColors.electric100,
        indicatorShape: const StadiumBorder(),
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return IconThemeData(
            size: 24,
            color: isSelected ? AppColors.electric600 : AppColors.gray400,
          );
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return TextStyle(
            fontFamily: 'Inter',
            fontSize: 11,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
            color: isSelected ? AppColors.electric600 : AppColors.gray400,
          );
        }),
      ),
    );
  }
}
```

---

## 5. Geliştirici Uygulama Kontrol Listesi (`.antigravityrules` Uyumlu)

- [ ] Bottom Navigation yalnızca **4 ana sekmeden** (`Ana Akış`, `Etkinlikler`, `Blog/Makaleler`, `Profil`) oluşmalı; **Bildirim** ikonu üst AppBar sağ bölümünde ayrı ikon butonu (`context.push('/notifications')`) olarak yer almalı.
- [ ] Tüm token değerleri doğrudan `AppColors`, `AppSpacing`, `AppRadii` üzerinden alınmalı; ekranlarda ham `Color(0xFF...)` yazılmamalı.
- [ ] Marka metni olarak tek bir `BrandWordmark` widget'ı kullanılmalı (`YYÜ TEKNOLOJİ TOPLULUĞU`); resmî logo geldiğinde yalnızca bu widget güncellenmeli.
- [ ] Login ve Register ekranlarında doğrulama kuralları [`CORE-SCREENS.md`](CORE-SCREENS.md) ile birebir eşleşmeli.
- [ ] JWT token'ları yalnızca `SecureStorageService` (`flutter_secure_storage`) içinde saklanmalı; parola veya token `debugPrint()` / `print()` ile konsola yazılmamalı.
- [ ] Sunucu hataları `AppStatusBanner` ile sade ve teknik detay içermeyen mesajlarla gösterilmeli.
