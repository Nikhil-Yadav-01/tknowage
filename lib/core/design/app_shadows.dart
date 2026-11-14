import 'package:flutter/material.dart';

/// Centralized Elevation & BoxShadow Tokens
class AppShadows {
  AppShadows._();

  static List<BoxShadow> get sm => [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.04),
          blurRadius: 6,
          offset: const Offset(0, 2),
        ),
      ];

  // Standard T9A Card Shadow
  static List<BoxShadow> get card => [
        const BoxShadow(
          color: Color(0x0D000000),
          blurRadius: 20,
          offset: Offset(0, 4),
        ),
      ];

  // Standard T9A Primary Button Elevation Glow
  static List<BoxShadow> get primaryButton => [
        const BoxShadow(
          color: Color(0x4035B6F6),
          blurRadius: 18,
          offset: Offset(0, 8),
        ),
      ];

  // Brand Badge / Hero Shadow
  static List<BoxShadow> get brandBadge => [
        const BoxShadow(
          color: Color(0x4000658E),
          blurRadius: 22,
          offset: Offset(0, 10),
        ),
      ];

  // Floating Bottom Nav Bar Shadow
  static List<BoxShadow> get navBar => [
        const BoxShadow(
          color: Color(0x14000000),
          blurRadius: 20,
          offset: Offset(0, -6),
        ),
      ];

  // Soft Header Shadow
  static List<BoxShadow> get softHeader => [
        const BoxShadow(
          color: Color(0x0D000000),
          blurRadius: 10,
          offset: Offset(0, 3),
        ),
      ];

  static List<BoxShadow> get md => [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.08),
          blurRadius: 12,
          offset: const Offset(0, 4),
        ),
      ];

  static List<BoxShadow> get lg => [
        BoxShadow(
          color: Colors.black.withValues(alpha: 0.12),
          blurRadius: 20,
          offset: const Offset(0, 8),
        ),
      ];

  static List<BoxShadow> get coloredPrimary => [
        BoxShadow(
          color: const Color(0xFF35B6F6).withValues(alpha: 0.25),
          blurRadius: 16,
          offset: const Offset(0, 6),
        ),
      ];
}
