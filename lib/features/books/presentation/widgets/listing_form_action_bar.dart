import 'dart:ui';

import 'package:flutter/material.dart';

import '../../../../core/utils/context_extensions.dart';

/// Sticky blurred footer action bar shared by Add Book & Edit Listing screens.
class ListingFormActionBar extends StatelessWidget {
  final String label;
  final IconData icon;
  final String? helperText;
  final bool isSubmitting;
  final bool enabled;
  final VoidCallback onPressed;

  const ListingFormActionBar({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon = Icons.check_circle_outline_rounded,
    this.helperText,
    this.isSubmitting = false,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isDark = context.theme.brightness == Brightness.dark;
    final isInteractive = enabled && !isSubmitting;

    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
        child: SafeArea(
          top: false,
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 12),
            decoration: BoxDecoration(
              color: colors.surface.withValues(alpha: 0.94),
              border: Border(
                top: BorderSide(color: colors.outlineVariant.withAlpha(70)),
              ),
              boxShadow: [
                BoxShadow(
                  color: isDark ? Colors.black26 : const Color(0x14000000),
                  blurRadius: 20,
                  offset: const Offset(0, -6),
                ),
              ],
            ),
            child: Align(
              alignment: Alignment.center,
              heightFactor: 1,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 720),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      width: double.infinity,
                      height: 54,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: isInteractive
                              ? LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: [
                                    colors.primaryContainer,
                                    colors.primary,
                                  ],
                                )
                              : null,
                          color: isInteractive
                              ? null
                              : colors.surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(28),
                          boxShadow: isInteractive
                              ? [
                                  BoxShadow(
                                    color: colors.primary.withAlpha(55),
                                    blurRadius: 14,
                                    offset: const Offset(0, 6),
                                  ),
                                ]
                              : null,
                        ),
                        child: Material(
                          color: Colors.transparent,
                          borderRadius: BorderRadius.circular(28),
                          child: InkWell(
                            onTap: isInteractive ? onPressed : null,
                            borderRadius: BorderRadius.circular(28),
                            child: Center(
                              child: isSubmitting
                                  ? SizedBox(
                                      width: 22,
                                      height: 22,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2.4,
                                        color: colors.onPrimary,
                                      ),
                                    )
                                  : Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          icon,
                                          color: isInteractive
                                              ? colors.onPrimary
                                              : colors.onSurfaceVariant,
                                          size: 20,
                                        ),
                                        const SizedBox(width: 8),
                                        Text(
                                          label,
                                          style: TextStyle(
                                            color: isInteractive
                                                ? colors.onPrimary
                                                : colors.onSurfaceVariant,
                                            fontSize: 15,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ],
                                    ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    if (helperText != null && helperText!.trim().isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text(
                        helperText!,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: colors.outline,
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
