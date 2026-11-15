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

  const AppThemeColors({
    required this.glassSurface,
    required this.badgeBackground,
    required this.cardBorder,
    required this.softBorder,
    required this.accentInfoBanner,
    required this.accentInfoText,
  });

  static final AppThemeColors light = AppThemeColors(
    glassSurface: Colors.white.withValues(alpha: 0.72),
    badgeBackground: const Color(0xFFD8EFFF),
    cardBorder: AppColors.borderLight,
    softBorder: AppColors.borderSoft,
    accentInfoBanner: const Color(0x335ABCFF),
    accentInfoText: const Color(0xFF004A6F),
  );

  static final AppThemeColors dark = AppThemeColors(
    glassSurface: const Color(0xFF1E293B).withValues(alpha: 0.72),
    badgeBackground: const Color(0xFF1E3A5F),
    cardBorder: AppColors.borderDark,
    softBorder: const Color(0x40334155),
    accentInfoBanner: const Color(0x331B4E7A),
    accentInfoText: const Color(0xFFBCE1FF),
  );

  @override
  AppThemeColors copyWith({
    Color? glassSurface,
    Color? badgeBackground,
    Color? cardBorder,
    Color? softBorder,
    Color? accentInfoBanner,
    Color? accentInfoText,
  }) {
    return AppThemeColors(
      glassSurface: glassSurface ?? this.glassSurface,
      badgeBackground: badgeBackground ?? this.badgeBackground,
      cardBorder: cardBorder ?? this.cardBorder,
      softBorder: softBorder ?? this.softBorder,
      accentInfoBanner: accentInfoBanner ?? this.accentInfoBanner,
      accentInfoText: accentInfoText ?? this.accentInfoText,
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
      accentInfoBanner: Color.lerp(
        accentInfoBanner,
        other.accentInfoBanner,
        t,
      )!,
      accentInfoText: Color.lerp(accentInfoText, other.accentInfoText, t)!,
    );
  }
}
