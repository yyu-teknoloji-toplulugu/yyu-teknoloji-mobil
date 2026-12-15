import 'package:flutter/material.dart';

/// YYÜ Teknoloji Topluluğu kurumsal renk paleti (docs/design/DESIGN-SYSTEM.md).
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

  static const LinearGradient deepTechGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [navy900, navy700, electric700],
  );

  static const LinearGradient cyberTurquoiseGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [navy950, Color(0xFF0D3554), turquoise700],
  );

  // Shadows
  static final List<BoxShadow> shadowSm = [
    BoxShadow(
      color: navy900.withValues(alpha: 0.06),
      blurRadius: 8,
      offset: const Offset(0, 2),
    ),
  ];

  static final List<BoxShadow> shadowMd = [
    BoxShadow(
      color: navy900.withValues(alpha: 0.09),
      blurRadius: 20,
      offset: const Offset(0, 6),
    ),
  ];

  static final List<BoxShadow> shadowNav = [
    BoxShadow(
      color: navy900.withValues(alpha: 0.06),
      blurRadius: 16,
      offset: const Offset(0, -4),
    ),
  ];

  static final List<BoxShadow> shadowCta = [
    BoxShadow(
      color: electric600.withValues(alpha: 0.24),
      blurRadius: 20,
      offset: const Offset(0, 8),
    ),
  ];
}
