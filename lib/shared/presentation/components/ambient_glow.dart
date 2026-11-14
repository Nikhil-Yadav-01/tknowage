import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';

/// Centralized ambient gradient orb for auth and modal backgrounds.
class AmbientGlow extends StatelessWidget {
  final double size;
  final Color glowColor;

  const AmbientGlow({
    super.key,
    this.size = 360,
    this.glowColor = AppColors.primaryLight,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [
            glowColor.withValues(alpha: 0.20),
            glowColor.withValues(alpha: 0.0),
          ],
        ),
      ),
    );
  }
}
