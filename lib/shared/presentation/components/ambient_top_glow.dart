import 'package:flutter/material.dart';

import '../../../core/utils/context_extensions.dart';

/// Subtle radial sky-blue ambient glow near the top of dark-mode screens.
/// Renders nothing when [AppThemeColors.ambientGlow] is transparent (light mode).
class AmbientTopGlow extends StatelessWidget {
  const AmbientTopGlow({super.key});

  @override
  Widget build(BuildContext context) {
    final glow = context.appThemeColors.ambientGlow;
    if (glow.a <= 0) return const SizedBox.shrink();

    return Positioned.fill(
      child: IgnorePointer(
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              center: const Alignment(0, -1.05),
              radius: 1.05,
              colors: [
                glow,
                glow.withValues(alpha: glow.a * 0.32),
                Colors.transparent,
              ],
              stops: const [0.0, 0.45, 1.0],
            ),
          ),
        ),
      ),
    );
  }
}
