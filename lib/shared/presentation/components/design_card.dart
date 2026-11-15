import 'dart:ui';
import 'package:flutter/material.dart';
import '../../../core/constants/app_shadows.dart';
import '../../../core/utils/context_extensions.dart';

/// Centralized T9A Card supporting solid white surfaces and translucent glass styles.
class DesignCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final VoidCallback? onTap;
  final Color? backgroundColor;
  final Border? border;
  final BorderRadius? borderRadius;
  final bool isGlass;
  final double? width;
  final double? height;
  final List<BoxShadow>? boxShadow;

  const DesignCard({
    super.key,
    required this.child,
    this.padding,
    this.onTap,
    this.backgroundColor,
    this.border,
    this.borderRadius,
    this.isGlass = false,
    this.width,
    this.height,
    this.boxShadow,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final themeColors = context.appThemeColors;
    final effectiveRadius = borderRadius ?? BorderRadius.circular(20);
    final effectiveBorder =
        border ??
        Border.all(
          color: isGlass ? themeColors.softBorder : colors.outlineVariant,
        );
    final effectiveBg =
        backgroundColor ??
        (isGlass ? themeColors.glassSurface : colors.surface);
    final effectiveShadow = boxShadow ?? AppShadows.card;

    Widget content = Container(
      width: width,
      height: height,
      padding: padding ?? const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: effectiveBg,
        borderRadius: effectiveRadius,
        border: effectiveBorder,
        boxShadow: effectiveShadow,
      ),
      child: child,
    );

    if (isGlass) {
      content = ClipRRect(
        borderRadius: effectiveRadius,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
          child: content,
        ),
      );
    }

    if (onTap != null) {
      return Material(
        color: Colors.transparent,
        borderRadius: effectiveRadius,
        child: InkWell(
          onTap: onTap,
          borderRadius: effectiveRadius,
          child: content,
        ),
      );
    }

    return content;
  }
}
