import 'package:flutter/material.dart';
import '../../../core/design/app_gradients.dart';
import '../../../core/design/app_shadows.dart';
import '../../../core/utils/context_extensions.dart';

enum ButtonVariant { gradient, solid, secondary, outline, text }

/// Centralized T9A Action Button supporting the signature gradient pill style,
/// solid brand fills, outlines, and loading states.
class CustomButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final ButtonVariant variant;
  final bool isLoading;
  final bool isEnabled;
  final IconData? icon;
  final IconData? trailingIcon;
  final double? width;
  final double height;
  final BorderRadius? borderRadius;
  final TextStyle? textStyle;
  final Color? backgroundColor;

  const CustomButton({
    super.key,
    required this.text,
    this.onPressed,
    this.variant = ButtonVariant.gradient,
    this.isLoading = false,
    this.isEnabled = true,
    this.icon,
    this.trailingIcon,
    this.width,
    this.height = 56.0,
    this.borderRadius,
    this.textStyle,
    this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final bool active = isEnabled && !isLoading && onPressed != null;
    final effectiveRadius = borderRadius ?? BorderRadius.circular(14);

    if (variant == ButtonVariant.gradient) {
      return AnimatedOpacity(
        duration: const Duration(milliseconds: 250),
        opacity: active ? 1.0 : 0.5,
        child: SizedBox(
          width: width ?? double.infinity,
          height: height,
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: effectiveRadius,
              gradient: active ? AppGradients.primary : AppGradients.disabled,
              boxShadow: active ? AppShadows.primaryButton : null,
            ),
            child: Material(
              color: Colors.transparent,
              borderRadius: effectiveRadius,
              child: InkWell(
                onTap: active ? onPressed : null,
                borderRadius: effectiveRadius,
                child: Center(child: _buildButtonContent(colors.onPrimary)),
              ),
            ),
          ),
        ),
      );
    }

    if (variant == ButtonVariant.solid) {
      return SizedBox(
        width: width ?? double.infinity,
        height: height,
        child: ElevatedButton(
          onPressed: active ? onPressed : null,
          style: ElevatedButton.styleFrom(
            backgroundColor: backgroundColor ?? colors.primary,
            foregroundColor: colors.onPrimary,
            elevation: 0,
            shape: RoundedRectangleBorder(borderRadius: effectiveRadius),
          ),
          child: _buildButtonContent(colors.onPrimary),
        ),
      );
    }

    if (variant == ButtonVariant.secondary) {
      return SizedBox(
        width: width ?? double.infinity,
        height: height,
        child: ElevatedButton(
          onPressed: active ? onPressed : null,
          style: ElevatedButton.styleFrom(
            backgroundColor: backgroundColor ?? colors.surfaceContainerLow,
            foregroundColor: colors.primary,
            elevation: 0,
            shape: RoundedRectangleBorder(borderRadius: effectiveRadius),
          ),
          child: _buildButtonContent(colors.primary),
        ),
      );
    }

    if (variant == ButtonVariant.outline) {
      return SizedBox(
        width: width ?? double.infinity,
        height: height,
        child: OutlinedButton(
          onPressed: active ? onPressed : null,
          style: OutlinedButton.styleFrom(
            backgroundColor: Colors.transparent,
            foregroundColor: colors.primary,
            elevation: 0,
            side: BorderSide(color: colors.primary, width: 1.5),
            shape: RoundedRectangleBorder(borderRadius: effectiveRadius),
          ),
          child: _buildButtonContent(colors.primary),
        ),
      );
    }

    return TextButton(
      onPressed: active ? onPressed : null,
      child: _buildButtonContent(colors.primary),
    );
  }

  Widget _buildButtonContent(Color defaultTextColor) {
    if (isLoading) {
      return SizedBox(
        width: 22,
        height: 22,
        child: CircularProgressIndicator(
          strokeWidth: 2.3,
          valueColor: AlwaysStoppedAnimation<Color>(defaultTextColor),
        ),
      );
    }

    final style =
        textStyle ??
        TextStyle(
          color: defaultTextColor,
          fontSize: 16,
          fontWeight: FontWeight.w700,
        );

    return Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (icon != null) ...[
          Icon(icon, size: 20, color: defaultTextColor),
          const SizedBox(width: 8),
        ],
        Flexible(
          child: Text(
            text,
            style: style,
            overflow: TextOverflow.ellipsis,
            maxLines: 1,
          ),
        ),
        if (trailingIcon != null) ...[
          const SizedBox(width: 8),
          Icon(trailingIcon, size: 20, color: defaultTextColor),
        ],
      ],
    );
  }
}
