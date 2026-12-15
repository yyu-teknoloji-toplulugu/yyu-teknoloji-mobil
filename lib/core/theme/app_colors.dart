import 'package:material_ui/material_ui.dart';

/// Tasarım sistemi (#4) ile güncellenmek üzere merkezi renk token'ları.
abstract final class AppColors {
  static const Color primary = Color(0xFF0B57D0);
  static const Color secondary = Color(0xFF00639B);

  // Light
  static const Color lightBackground = Color(0xFFF8FAFD);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightTextPrimary = Color(0xFF1A1C1E);
  static const Color lightTextSecondary = Color(0xFF5E6368);

  // Dark
  static const Color darkBackground = Color(0xFF111315);
  static const Color darkSurface = Color(0xFF1C1F22);
  static const Color darkTextPrimary = Color(0xFFE3E5E8);
  static const Color darkTextSecondary = Color(0xFF9AA0A6);

  // Semantic
  static const Color error = Color(0xFFBA1A1A);
  static const Color success = Color(0xFF146C2E);
}
