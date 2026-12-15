import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tknowage/core/design/app_colors.dart';
import 'package:tknowage/core/theme/app_theme.dart';
import 'package:tknowage/core/theme/app_theme_colors.dart';

void main() {
  group('AppTheme Dark & Light Tokens', () {
    test('darkTheme exposes high-contrast obsidian & sky-blue palette', () {
      final theme = AppTheme.darkTheme;
      final colors = theme.colorScheme;
      final ext = theme.extension<AppThemeColors>()!;

      expect(theme.scaffoldBackgroundColor, const Color(0xFF090F1A));
      expect(colors.surface, const Color(0xFF121B2B));
      expect(colors.primary, const Color(0xFF38BDF8));
      expect(colors.onPrimary, const Color(0xFF061523));
      expect(colors.onSurfaceVariant, const Color(0xFF94A3B8));
      expect(colors.error, const Color(0xFFF87171));

      expect(ext.cardBorder, const Color(0x12FFFFFF));
      expect(ext.hairlineDivider, const Color(0x0FFFFFFF));
      expect(ext.navBarSurface, const Color(0xFF0D1422).withValues(alpha: 0.94));
      expect(ext.navBarBorder, const Color(0x14FFFFFF));
      expect(ext.navActivePill, const Color(0xFF29B6F6));
      expect(ext.navActiveForeground, Colors.white);
      expect(ext.ambientGlow.a, greaterThan(0));
    });

    test('lightTheme preserves brand colors and disables dark ambient glow', () {
      final theme = AppTheme.lightTheme;
      final ext = theme.extension<AppThemeColors>()!;

      expect(theme.colorScheme.primary, AppColors.primary);
      expect(theme.colorScheme.onPrimary, Colors.white);
      expect(theme.scaffoldBackgroundColor, AppColors.backgroundLight);
      expect(ext.ambientGlow, Colors.transparent);
      expect(ext.navActiveForeground, AppColors.primary);
    });
  });
}
