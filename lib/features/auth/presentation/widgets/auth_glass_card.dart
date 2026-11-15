import 'dart:ui';
import 'package:flutter/material.dart';
import '../../../../core/utils/context_extensions.dart';

class AuthGlassCard extends StatelessWidget {
  final Widget child;
  final double borderRadius;
  final EdgeInsetsGeometry padding;

  const AuthGlassCard({
    required this.child,
    this.borderRadius = 24,
    this.padding = const EdgeInsets.all(24),
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final themeColors = context.appThemeColors;
    final isDark = context.theme.brightness == Brightness.dark;

    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Container(
          width: double.infinity,
          padding: padding,
          decoration: BoxDecoration(
            color: themeColors.glassSurface,
            borderRadius: BorderRadius.circular(borderRadius),
            border: Border.all(color: themeColors.cardBorder),
            boxShadow: [
              BoxShadow(
                color: isDark ? Colors.black26 : const Color(0x0F00658E),
                blurRadius: 20,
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
