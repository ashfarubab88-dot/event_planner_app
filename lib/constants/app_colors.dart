import 'package:flutter/material.dart';

class AppColors {
  // Primary colors (Material 3 style)
  static const Color primary = Color(0xFF6366F1); // Indigo
  static const Color onPrimary = Color(0xFFFFFFFF);
  static const Color primaryContainer = Color(0xFFE0E7FF);
  static const Color onPrimaryContainer = Color(0xFF1E1B4B);

  // Secondary colors
  static const Color secondary = Color(0xFF06B6D4); // Cyan
  static const Color onSecondary = Color(0xFFFFFFFF);
  static const Color secondaryContainer = Color(0xFFCFFAFE);
  static const Color onSecondaryContainer = Color(0xFF082F37);

  // Tertiary colors
  static const Color tertiary = Color(0xFF7C3AED); // Violet
  static const Color onTertiary = Color(0xFFFFFFFF);
  static const Color tertiaryContainer = Color(0xFFEDE9FE);
  static const Color onTertiaryContainer = Color(0xFF4C1D95);

  // Neutral colors
  static const Color background = Color(0xFFFAFAFA);
  static const Color onBackground = Color(0xFF1F2937);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color onSurface = Color(0xFF1F2937);
  static const Color surfaceVariant = Color(0xFFF3F4F6);
  static const Color onSurfaceVariant = Color(0xFF6B7280);

  // Error colors
  static const Color error = Color(0xFFDC2626);
  static const Color onError = Color(0xFFFFFFFF);
  static const Color errorContainer = Color(0xFFFEE2E2);
  static const Color onErrorContainer = Color(0xFF7F1D1D);

  // Success color
  static const Color success = Color(0xFF16A34A);
  static const Color onSuccess = Color(0xFFFFFFFF);

  // Warning color
  static const Color warning = Color(0xFFEA580C);

  // Info color
  static const Color info = Color(0xFF0284C7);

  // Outline color
  static const Color outline = Color(0xFFD1D5DB);
  static const Color outlineVariant = Color(0xFFE5E7EB);

  // Shadow color
  static const Color shadow = Color(0x1F000000);

  // Disabled color
  static const Color disabled = Color(0xFFD1D5DB);

  // Text colors
  static const Color textPrimary = Color(0xFF1F2937);
  static const Color textSecondary = Color(0xFF6B7280);
  static const Color textTertiary = Color(0xFF9CA3AF);

  // Gradient colors
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [primary, tertiary],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient secondaryGradient = LinearGradient(
    colors: [secondary, primary],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
}
