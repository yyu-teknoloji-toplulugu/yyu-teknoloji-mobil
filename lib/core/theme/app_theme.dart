import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'app_colors.dart';
import 'app_spacing.dart';

/// YYÜ Teknoloji Topluluğu Material 3 tema yapılandırması.
abstract final class AppTheme {
  static TextTheme _buildTextTheme() {
    final base = GoogleFonts.interTextTheme();
    return base.copyWith(
      displayLarge: base.displayLarge?.copyWith(
        fontSize: 32,
        height: 1.25,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.6,
        color: AppColors.navy900,
      ),
      headlineLarge: base.headlineLarge?.copyWith(
        fontSize: 26,
        height: 1.31,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.4,
        color: AppColors.navy900,
      ),
      headlineMedium: base.headlineMedium?.copyWith(
        fontSize: 22,
        height: 1.36,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.3,
        color: AppColors.navy900,
      ),
      titleLarge: base.titleLarge?.copyWith(
        fontSize: 18,
        height: 1.44,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.2,
        color: AppColors.navy900,
      ),
      titleMedium: base.titleMedium?.copyWith(
        fontSize: 16,
        height: 1.50,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.1,
        color: AppColors.navy900,
      ),
      titleSmall: base.titleSmall?.copyWith(
        fontSize: 14,
        height: 1.43,
        fontWeight: FontWeight.w600,
        color: AppColors.navy900,
      ),
      bodyLarge: base.bodyLarge?.copyWith(
        fontSize: 16,
        height: 1.50,
        fontWeight: FontWeight.w400,
        color: AppColors.gray900,
      ),
      bodyMedium: base.bodyMedium?.copyWith(
        fontSize: 14,
        height: 1.45,
        fontWeight: FontWeight.w400,
        color: AppColors.gray600,
      ),
      bodySmall: base.bodySmall?.copyWith(
        fontSize: 12,
        height: 1.50,
        fontWeight: FontWeight.w400,
        letterSpacing: 0.1,
        color: AppColors.gray600,
      ),
      labelLarge: base.labelLarge?.copyWith(
        fontSize: 14,
        height: 1.43,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.1,
        color: AppColors.navy900,
      ),
      labelMedium: base.labelMedium?.copyWith(
        fontSize: 12,
        height: 1.33,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.2,
        color: AppColors.navy900,
      ),
      labelSmall: base.labelSmall?.copyWith(
        fontSize: 11,
        height: 1.27,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.2,
        color: AppColors.gray600,
      ),
    );
  }

  static ThemeData get light {
    final textTheme = _buildTextTheme();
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
      colorScheme: colorScheme,
      textTheme: textTheme,
      scaffoldBackgroundColor: AppColors.gray50,
      appBarTheme: AppBarTheme(
        backgroundColor: AppColors.white,
        foregroundColor: AppColors.navy900,
        elevation: 0,
        scrolledUnderElevation: 0.5,
        surfaceTintColor: Colors.transparent,
        centerTitle: false,
        titleTextStyle: textTheme.titleLarge,
        shape: const Border(
          bottom: BorderSide(color: AppColors.gray200, width: 1),
        ),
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
          textStyle: textTheme.titleMedium?.copyWith(color: AppColors.white),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.navy900,
          backgroundColor: AppColors.white,
          minimumSize: const Size.fromHeight(52),
          side: const BorderSide(color: AppColors.gray200, width: 1.5),
          shape: const RoundedRectangleBorder(borderRadius: AppRadii.button),
          textStyle: textTheme.labelLarge,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppColors.white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg,
          vertical: 14,
        ),
        hintStyle: textTheme.bodyMedium?.copyWith(color: AppColors.gray400),
        border: const OutlineInputBorder(
          borderRadius: AppRadii.input,
          borderSide: BorderSide(color: AppColors.gray200),
        ),
        enabledBorder: const OutlineInputBorder(
          borderRadius: AppRadii.input,
          borderSide: BorderSide(color: AppColors.gray200),
        ),
        focusedBorder: const OutlineInputBorder(
          borderRadius: AppRadii.input,
          borderSide: BorderSide(color: AppColors.electric600, width: 1.5),
        ),
        errorBorder: const OutlineInputBorder(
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
      dividerTheme: const DividerThemeData(
        color: AppColors.gray200,
        thickness: 1,
        space: 1,
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: AppColors.white,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadii.xxl)),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: 68,
        backgroundColor: AppColors.white,
        surfaceTintColor: Colors.transparent,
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
          return textTheme.labelSmall?.copyWith(
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
            color: isSelected ? AppColors.electric600 : AppColors.gray400,
          );
        }),
      ),
    );
  }
}
