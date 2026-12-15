import 'package:flutter/material.dart';
import '../design/app_colors.dart';

/// Custom theme extension for tokens unique to the T9A design system
class AppThemeColors extends ThemeExtension<AppThemeColors> {
  final Color glassSurface;
  final Color badgeBackground;
  final Color cardBorder;
  final Color softBorder;
  final Color accentInfoBanner;
  final Color accentInfoText;
  final Color navBarSurface;
  final Color navBarBorder;
  final Color navActivePill;
  final Color navActiveForeground;
  final Color hairlineDivider;
  final Color ambientGlow;
  final Color statCardTopHighlight;

  const AppThemeColors({
    required this.glassSurface,
    required this.badgeBackground,
    required this.cardBorder,
    required this.softBorder,
    required this.accentInfoBanner,
    required this.accentInfoText,
    required this.navBarSurface,
    required this.navBarBorder,
    required this.navActivePill,
    required this.navActiveForeground,
    required this.hairlineDivider,
    required this.ambientGlow,
    required this.statCardTopHighlight,
  });

  static final AppThemeColors light = AppThemeColors(
    glassSurface: Colors.white.withValues(alpha: 0.72),
    badgeBackground: const Color(0xFFD8EFFF),
    cardBorder: AppColors.borderLight,
    softBorder: AppColors.borderSoft,
    accentInfoBanner: const Color(0x335ABCFF),
    accentInfoText: const Color(0xFF004A6F),
    navBarSurface: Colors.white.withValues(alpha: 0.85),
    navBarBorder: AppColors.outlineVariant.withAlpha(80),
    navActivePill: AppColors.primaryLight.withAlpha(90),
    navActiveForeground: AppColors.primary,
    hairlineDivider: AppColors.borderSubtle,
    ambientGlow: Colors.transparent,
    statCardTopHighlight: Colors.white.withValues(alpha: 0.65),
  );

  static final AppThemeColors dark = AppThemeColors(
    glassSurface: const Color(0xFF121B2B).withValues(alpha: 0.90),
    badgeBackground: const Color(0x2438BDF8),
    cardBorder: AppColors.borderDark,
    softBorder: const Color(0x0FFFFFFF),
    accentInfoBanner: const Color(0x2438BDF8),
    accentInfoText: const Color(0xFF38BDF8),
    navBarSurface: const Color(0xFF0D1422).withValues(alpha: 0.94),
    navBarBorder: const Color(0x14FFFFFF),
    navActivePill: const Color(0xFF29B6F6),
    navActiveForeground: Colors.white,
    hairlineDivider: const Color(0x0FFFFFFF),
    ambientGlow: const Color(0x1F38BDF8),
    statCardTopHighlight: const Color(0x14FFFFFF),
  );

  @override
  AppThemeColors copyWith({
    Color? glassSurface,
    Color? badgeBackground,
    Color? cardBorder,
    Color? softBorder,
    Color? accentInfoBanner,
    Color? accentInfoText,
    Color? navBarSurface,
    Color? navBarBorder,
    Color? navActivePill,
    Color? navActiveForeground,
    Color? hairlineDivider,
    Color? ambientGlow,
    Color? statCardTopHighlight,
  }) {
    return AppThemeColors(
      glassSurface: glassSurface ?? this.glassSurface,
      badgeBackground: badgeBackground ?? this.badgeBackground,
      cardBorder: cardBorder ?? this.cardBorder,
      softBorder: softBorder ?? this.softBorder,
      accentInfoBanner: accentInfoBanner ?? this.accentInfoBanner,
      accentInfoText: accentInfoText ?? this.accentInfoText,
      navBarSurface: navBarSurface ?? this.navBarSurface,
      navBarBorder: navBarBorder ?? this.navBarBorder,
      navActivePill: navActivePill ?? this.navActivePill,
      navActiveForeground: navActiveForeground ?? this.navActiveForeground,
      hairlineDivider: hairlineDivider ?? this.hairlineDivider,
      ambientGlow: ambientGlow ?? this.ambientGlow,
      statCardTopHighlight: statCardTopHighlight ?? this.statCardTopHighlight,
    );
  }

  @override
  AppThemeColors lerp(ThemeExtension<AppThemeColors>? other, double t) {
    if (other is! AppThemeColors) return this;
    return AppThemeColors(
      glassSurface: Color.lerp(glassSurface, other.glassSurface, t)!,
      badgeBackground: Color.lerp(badgeBackground, other.badgeBackground, t)!,
      cardBorder: Color.lerp(cardBorder, other.cardBorder, t)!,
      softBorder: Color.lerp(softBorder, other.softBorder, t)!,
      accentInfoBanner: Color.lerp(accentInfoBanner, other.accentInfoBanner, t)!,
      accentInfoText: Color.lerp(accentInfoText, other.accentInfoText, t)!,
      navBarSurface: Color.lerp(navBarSurface, other.navBarSurface, t)!,
      navBarBorder: Color.lerp(navBarBorder, other.navBarBorder, t)!,
      navActivePill: Color.lerp(navActivePill, other.navActivePill, t)!,
      navActiveForeground:
          Color.lerp(navActiveForeground, other.navActiveForeground, t)!,
      hairlineDivider: Color.lerp(hairlineDivider, other.hairlineDivider, t)!,
      ambientGlow: Color.lerp(ambientGlow, other.ambientGlow, t)!,
      statCardTopHighlight:
          Color.lerp(statCardTopHighlight, other.statCardTopHighlight, t)!,
    );
  }
}
