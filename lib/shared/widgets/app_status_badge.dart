import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';

enum AppBadgeTone { navy, electric, turquoise, success, warning, error, neutral }

/// Kategori, etiket ve katılım durumu rozet bileşeni.
class AppStatusBadge extends StatelessWidget {
  const AppStatusBadge({
    super.key,
    required this.label,
    this.tone = AppBadgeTone.electric,
    this.icon,
    this.solid = false,
  });

  final String label;
  final AppBadgeTone tone;
  final IconData? icon;
  final bool solid;

  @override
  Widget build(BuildContext context) {
    final (Color bg, Color fg, Color border) = switch (tone) {
      AppBadgeTone.navy => solid
          ? (AppColors.navy900, AppColors.white, AppColors.navy900)
          : (AppColors.navy100, AppColors.navy900, Colors.transparent),
      AppBadgeTone.electric => solid
          ? (AppColors.electric600, AppColors.white, AppColors.electric600)
          : (AppColors.electric100, AppColors.electric600, AppColors.infoBorder),
      AppBadgeTone.turquoise => solid
          ? (AppColors.turquoise500, AppColors.navy950, AppColors.turquoise500)
          : (AppColors.turquoise100, AppColors.turquoise700, Colors.transparent),
      AppBadgeTone.success => solid
          ? (AppColors.success, AppColors.white, AppColors.success)
          : (AppColors.successSurface, AppColors.successText, AppColors.successBorder),
      AppBadgeTone.warning => solid
          ? (AppColors.warning, AppColors.white, AppColors.warning)
          : (AppColors.warningSurface, AppColors.warningText, AppColors.warningBorder),
      AppBadgeTone.error => solid
          ? (AppColors.error, AppColors.white, AppColors.error)
          : (AppColors.errorSurface, AppColors.errorText, AppColors.errorBorder),
      AppBadgeTone.neutral => (
          AppColors.gray100,
          AppColors.gray600,
          AppColors.gray200,
        ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: AppRadii.pill,
        border: border == Colors.transparent ? null : Border.all(color: border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 13.5, color: fg),
            const SizedBox(width: 5),
          ],
          Text(
            label,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              color: fg,
              height: 1.15,
            ),
          ),
        ],
      ),
    );
  }
}
