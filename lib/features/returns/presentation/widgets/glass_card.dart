import 'dart:ui';
import 'package:flutter/material.dart';
import '../../../../core/utils/context_extensions.dart';

class GlassCard extends StatelessWidget {
  final Widget child;

  const GlassCard({required this.child, super.key});

  @override
  Widget build(BuildContext context) {
    final themeColors = context.appThemeColors;
    final isDark = context.theme.brightness == Brightness.dark;

    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: themeColors.glassSurface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: themeColors.cardBorder),
            boxShadow: [
              BoxShadow(
                color: isDark ? Colors.black26 : const Color(0x0D000000),
                blurRadius: 16,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: child,
        ),
      ),
    );
  }
}
