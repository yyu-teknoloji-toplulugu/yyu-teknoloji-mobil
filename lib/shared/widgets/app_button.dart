import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_spacing.dart';

enum AppButtonVariant { primary, secondary, turquoiseSoft, outlined, ghost }

/// Tasarım sistemine uygun yeniden kullanılabilir buton bileşeni.
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.icon,
    this.isLoading = false,
    this.compact = false,
    this.expanded = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final IconData? icon;
  final bool isLoading;
  final bool compact;
  final bool expanded;

  @override
  Widget build(BuildContext context) {
    final isDisabled = onPressed == null || isLoading;
    final height = compact ? 44.0 : 52.0;

    final Color bg;
    final Color fg;
    final BorderSide? border;
    final List<BoxShadow>? shadow;

    switch (variant) {
      case AppButtonVariant.primary:
        bg = isDisabled ? AppColors.gray200 : AppColors.electric600;
        fg = isDisabled ? AppColors.gray400 : AppColors.white;
        border = null;
        shadow = isDisabled ? null : AppColors.shadowCta;
      case AppButtonVariant.secondary:
        bg = isDisabled ? AppColors.gray200 : AppColors.navy900;
        fg = isDisabled ? AppColors.gray400 : AppColors.white;
        border = null;
        shadow = null;
      case AppButtonVariant.turquoiseSoft:
        bg = isDisabled ? AppColors.gray100 : AppColors.turquoise100;
        fg = isDisabled ? AppColors.gray400 : AppColors.turquoise700;
        border = BorderSide(
          color: isDisabled ? AppColors.gray200 : AppColors.turquoise500,
          width: 1,
        );
        shadow = null;
      case AppButtonVariant.outlined:
        bg = isDisabled ? AppColors.gray50 : AppColors.white;
        fg = isDisabled ? AppColors.gray400 : AppColors.navy900;
        border = const BorderSide(color: AppColors.gray200, width: 1.5);
        shadow = null;
      case AppButtonVariant.ghost:
        bg = Colors.transparent;
        fg = isDisabled ? AppColors.gray400 : AppColors.electric600;
        border = null;
        shadow = null;
    }

    final child = isLoading
        ? SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2.2,
              valueColor: AlwaysStoppedAnimation<Color>(fg),
            ),
          )
        : Row(
            mainAxisSize: expanded ? MainAxisSize.max : MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[
                Icon(icon, size: compact ? 18 : 20, color: fg),
                const SizedBox(width: AppSpacing.sm),
              ],
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    fontSize: compact ? 14 : 15.5,
                    fontWeight: FontWeight.w600,
                    color: fg,
                  ),
                ),
              ),
            ],
          );

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: AppRadii.button,
        boxShadow: shadow,
      ),
      child: Material(
        color: bg,
        borderRadius: AppRadii.button,
        child: InkWell(
          onTap: isDisabled ? null : onPressed,
          borderRadius: AppRadii.button,
          child: Container(
            height: height,
            width: expanded ? double.infinity : null,
            padding: EdgeInsets.symmetric(
              horizontal: compact ? AppSpacing.lg : AppSpacing.xl,
            ),
            decoration: BoxDecoration(
              borderRadius: AppRadii.button,
              border: border != null ? Border.fromBorderSide(border) : null,
            ),
            alignment: Alignment.center,
            child: child,
          ),
        ),
      ),
    );
  }
}
