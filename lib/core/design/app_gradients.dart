import 'package:flutter/material.dart';
import 'app_colors.dart';

/// Centralized Linear & Radial Gradient Tokens
class AppGradients {
  AppGradients._();

  // Signature T9A Primary Gradient (Sky to Ocean)
  static const LinearGradient primary = LinearGradient(
    colors: [Color(0xFF35B6F6), Color(0xFF00658E)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient primaryReversed = LinearGradient(
    colors: [Color(0xFF00658E), Color(0xFF35B6F6)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // Home Hero Banner Gradient
  static const LinearGradient banner = LinearGradient(
    colors: [Color(0xFF35B6F6), Color(0xFF0873A8)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // Splash Screen Animated Gradient Colors
  static const List<Color> splashColors = [
    Color(0xFF081A33),
    Color(0xFF35B6F6),
    Color(0xFF66D5FF),
  ];

  // Disabled Button Gradient
  static const LinearGradient disabled = LinearGradient(
    colors: [Color(0xFFB8C4CC), Color(0xFF8E9AA2)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient accent = LinearGradient(
    colors: [Color(0xFF35B6F6), Color(0xFF00658E)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient success = LinearGradient(
    colors: [Color(0xFF16A34A), Color(0xFF15803D)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient warning = LinearGradient(
    colors: [Color(0xFFF59E0B), Color(0xFFD97706)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient header = LinearGradient(
    colors: [AppColors.primaryLight, AppColors.primary],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient cardOverlay = LinearGradient(
    colors: [Colors.black54, Colors.transparent],
    begin: Alignment.bottomCenter,
    end: Alignment.topCenter,
  );
}
