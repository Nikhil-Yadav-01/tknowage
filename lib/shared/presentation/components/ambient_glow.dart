import 'package:flutter/material.dart';
import '../../../core/utils/context_extensions.dart';

/// Centralized ambient gradient orb for auth and modal backgrounds.
class AmbientGlow extends StatelessWidget {
  final double size;
  final Color? glowColor;

  const AmbientGlow({super.key, this.size = 360, this.glowColor});

  @override
  Widget build(BuildContext context) {
    final effectiveGlowColor = glowColor ?? context.colors.primaryContainer;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [
            effectiveGlowColor.withValues(alpha: 0.20),
            effectiveGlowColor.withValues(alpha: 0.0),
          ],
        ),
      ),
    );
  }
}
