import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

enum TechVisualTheme { navyElectric, navyTurquoise, indigoCyan, midnightBlue }

/// Çevrimdışı ve yüksek çözünürlüklü teknoloji temalı görsel kapak bileşeni.
class TechVisualBanner extends StatelessWidget {
  const TechVisualBanner({
    super.key,
    required this.icon,
    required this.theme,
    this.height = 156,
    this.borderRadius,
    this.child,
  });

  final IconData icon;
  final TechVisualTheme theme;
  final double height;
  final BorderRadius? borderRadius;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final (List<Color> colors, Color glowColor, Color accentColor) =
        switch (theme) {
          TechVisualTheme.navyElectric => (
              [AppColors.navy950, AppColors.navy900, AppColors.electric700],
              AppColors.electric500,
              AppColors.turquoise400,
            ),
          TechVisualTheme.navyTurquoise => (
              [AppColors.navy950, const Color(0xFF0D3554), AppColors.turquoise700],
              AppColors.turquoise400,
              AppColors.electric100,
            ),
          TechVisualTheme.indigoCyan => (
              [const Color(0xFF0B1736), AppColors.navy800, const Color(0xFF1557B0)],
              AppColors.turquoise400,
              AppColors.turquoise400,
            ),
          TechVisualTheme.midnightBlue => (
              [AppColors.navy950, AppColors.navy800, AppColors.navy700],
              AppColors.electric500,
              AppColors.turquoise400,
            ),
        };

    return ClipRRect(
      borderRadius: borderRadius ?? BorderRadius.zero,
      child: SizedBox(
        height: height,
        width: double.infinity,
        child: Stack(
          fit: StackFit.expand,
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: colors,
                ),
              ),
            ),
            // Dekoratif teknoloji grid deseni
            CustomPaint(
              painter: _TechGridPainter(
                lineColor: AppColors.white.withValues(alpha: 0.06),
              ),
            ),
            // Sağ üst radyal parıltı
            Positioned(
              right: -28,
              top: -28,
              child: Container(
                width: 140,
                height: 140,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      glowColor.withValues(alpha: 0.34),
                      glowColor.withValues(alpha: 0.0),
                    ],
                  ),
                ),
              ),
            ),
            // Alt sol turkuaz vurgu halkası
            Positioned(
              left: -36,
              bottom: -44,
              child: Container(
                width: 120,
                height: 120,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      accentColor.withValues(alpha: 0.2),
                      accentColor.withValues(alpha: 0.0),
                    ],
                  ),
                ),
              ),
            ),
            // Sağ alt soyut teknoloji ikonu
            Positioned(
              right: 16,
              bottom: 12,
              child: Container(
                width: 68,
                height: 68,
                decoration: BoxDecoration(
                  color: AppColors.white.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: AppColors.white.withValues(alpha: 0.14),
                  ),
                ),
                child: Icon(
                  icon,
                  size: 34,
                  color: AppColors.white.withValues(alpha: 0.85),
                ),
              ),
            ),
            if (child != null) child!,
          ],
        ),
      ),
    );
  }
}

class _TechGridPainter extends CustomPainter {
  const _TechGridPainter({required this.lineColor});

  final Color lineColor;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = lineColor
      ..strokeWidth = 1;

    const step = 26.0;
    for (double x = 0; x <= size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (double y = 0; y <= size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _TechGridPainter oldDelegate) =>
      oldDelegate.lineColor != lineColor;
}
