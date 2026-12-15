import 'package:flutter/material.dart';

/// Centralized Design System Color Tokens
class AppColors {
  AppColors._();

  // Primary Brand Colors (T9A Brand)
  static const Color primary = Color(0xFF00658E);
  static const Color primaryDark = Color(0xFF004A6F);
  static const Color primaryLight = Color(0xFF35B6F6);
  static const Color primaryContainer = Color(0xFF35B6F6);

  // Secondary & Tertiary Colors
  static const Color secondary = Color(0xFF006495);
  static const Color secondaryDark = Color(0xFF004462);
  static const Color secondaryLight = Color(0xFF5ABCFF);
  static const Color secondaryContainer = Color(0xFF5ABCFF);
  static const Color tertiary = Color(0xFF006494);
  static const Color tertiaryContainer = Color(0xFF64B3EC);

  // Neutral / Background Colors (Light Mode)
  static const Color backgroundLight = Color(0xFFF6FAFF);
  static const Color backgroundAlt = Color(0xFFF4FAFD);
  static const Color surfaceLight = Color(0xFFFFFFFF);
  static const Color surfaceContainerLow = Color(0xFFF0F4F9);
  static const Color surfaceContainer = Color(0xFFEAEFF4);
  static const Color surfaceContainerHigh = Color(0xFFE4E9EE);
  static const Color surfaceContainerHighest = Color(0xFFDEE3E8);
  static const Color surfaceVariantLight = Color(0xFFF0F4F9);

  // Typography & Content Colors
  static const Color textPrimaryLight = Color(0xFF171C20);
  static const Color textSecondaryLight = Color(0xFF3E4850);
  static const Color onSurface = Color(0xFF171C20);
  static const Color onSurfaceVariant = Color(0xFF3E4850);
  static const Color darkText = Color(0xFF171C20);
  static const Color bodyText = Color(0xFF3E4850);
  static const Color textMuted = Color(0xFF6E7881);
  static const Color textHint = Color(0xFF8B969E);

  // Outlines & Borders
  static const Color outline = Color(0xFF6E7881);
  static const Color outlineVariant = Color(0xFFBDC8D1);
  static const Color borderLight = Color(0xFFE0E8ED);
  static const Color borderSoft = Color(0x80E0E8ED);
  static const Color borderSubtle = Color(0x4DBDC8D1);

  // Shadows
  static const Color shadowLight = Color(0x0D000000);
  static const Color shadowGlow = Color(0x4035B6F6);
  static const Color shadowNavy = Color(0x4000658E);

  // Neutral / Background Colors (Dark Mode)
  static const Color primaryDarkMode = Color(0xFF38BDF8);
  static const Color onPrimaryDarkMode = Color(0xFF061523);
  static const Color primaryContainerDarkMode = Color(0xFF0EA5E9);
  static const Color onPrimaryContainerDarkMode = Color(0xFFE0F2FE);
  static const Color backgroundDark = Color(0xFF090F1A);
  static const Color surfaceDark = Color(0xFF121B2B);
  static const Color surfaceContainerLowDark = Color(0xFF0F1726);
  static const Color surfaceContainerDark = Color(0xFF192438);
  static const Color surfaceContainerHighDark = Color(0xFF223047);
  static const Color surfaceContainerHighestDark = Color(0xFF2B3B54);
  static const Color surfaceVariantDark = Color(0xFF223047);
  static const Color textPrimaryDark = Color(0xFFF8FAFC);
  static const Color textSecondaryDark = Color(0xFF94A3B8);
  static const Color outlineDark = Color(0xFF64748B);
  static const Color outlineVariantDark = Color(0x14FFFFFF);
  static const Color borderDark = Color(0x12FFFFFF);
  static const Color errorDarkMode = Color(0xFFF87171);
  static const Color onErrorDarkMode = Color(0xFF450A0A);
  static const Color errorContainerDarkMode = Color(0xFF450A0A);
  static const Color onErrorContainerDarkMode = Color(0xFFFECACA);

  // System & Feedback Colors
  static const Color success = Color(0xFF16A34A);
  static const Color warning = Color(0xFFFFB400);
  static const Color star = Color(0xFFFFB400);
  static const Color error = Color(0xFFBA1A1A);
  static const Color errorContainer = Color(0xFFFFDAD6);
  static const Color info = Color(0xFF35B6F6);

  // Dynamic Theme Gradients
  static LinearGradient primaryGradient([BuildContext? context]) {
    if (context != null) {
      final scheme = Theme.of(context).colorScheme;
      return LinearGradient(
        colors: [scheme.primaryContainer, scheme.primary],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      );
    }
    return const LinearGradient(
      colors: [primaryLight, primary],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    );
  }
}
