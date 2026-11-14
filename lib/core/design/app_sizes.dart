import 'package:flutter/material.dart';
import '../responsive/responsive.dart';

/// Centralized Component Sizes & Dimension Limits
class AppSizes {
  AppSizes._();

  // Max Content Widths for Ultra-Wide / Tablet displays
  static const double maxContentWidth = 1280.0;
  static const double maxModalWidth = 560.0;
  static const double authCardMaxWidth = 440.0;
  static const double formMaxWidth = 600.0;
  static const double listMaxWidth = 700.0;
  static const double sidebarWidth = 260.0;
  static const double railWidth = 80.0;

  // Component Heights
  static const double appBarHeight = 64.0;
  static const double homeHeaderHeight = 72.0;
  static const double bottomNavBarHeight = 82.0;
  static const double buttonHeightSm = 36.0;
  static const double buttonHeightMd = 48.0;
  static const double buttonHeightForm = 54.0;
  static const double buttonHeightLg = 56.0;

  // Avatar & Icon Sizes
  static const double avatarHeader = 44.0;
  static const double avatarProfile = 80.0;
  static const double brandLogoBox = 80.0;
  static const double iconSm = 16.0;
  static const double iconMd = 24.0;
  static const double iconLg = 32.0;

  // Book Cover Sizes
  static const double bookCoverListWidth = 80.0;
  static const double bookCoverListHeight = 120.0;
  static const double bookCoverGridWidth = 140.0;
  static const double bookCoverGridHeight = 210.0;
  static const double bookCoverHeroHeight = 220.0;

  // Glow Orbs
  static const double glowOrbSmall = 360.0;
  static const double glowOrbLarge = 600.0;

  /// Dynamic Header Bar Height based on device tier
  static double headerHeight(BuildContext context) {
    return Responsive.of<double>(
      context,
      compact: 110.0,
      medium: 130.0,
      expanded: 150.0,
      large: 160.0,
    );
  }
}
