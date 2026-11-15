import 'dart:ui';
import 'package:flutter/material.dart';
import '../../../../core/utils/context_extensions.dart';

class ReturnActionBar extends StatelessWidget {
  final bool isSubmitting;
  final VoidCallback onConfirm;

  const ReturnActionBar({
    required this.isSubmitting,
    required this.onConfirm,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isDark = context.theme.brightness == Brightness.dark;

    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16),
        child: SafeArea(
          top: false,
          child: Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 12),
            decoration: BoxDecoration(
              color: colors.surface.withValues(alpha: 0.92),
              border: Border(
                top: BorderSide(color: colors.outlineVariant.withAlpha(60)),
              ),
              boxShadow: [
                BoxShadow(
                  color: isDark ? Colors.black26 : const Color(0x12000000),
                  blurRadius: 22,
                  offset: const Offset(0, -8),
                ),
              ],
            ),
            child: Align(
              alignment: Alignment.center,
              heightFactor: 1,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 700),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [colors.primaryContainer, colors.primary],
                          ),
                          borderRadius: BorderRadius.circular(30),
                          boxShadow: [
                            BoxShadow(
                              color: colors.primary.withAlpha(51),
                              blurRadius: 16,
                              offset: const Offset(0, 7),
                            ),
                          ],
                        ),
                        child: Material(
                          color: Colors.transparent,
                          borderRadius: BorderRadius.circular(30),
                          child: InkWell(
                            onTap: isSubmitting ? null : onConfirm,
                            borderRadius: BorderRadius.circular(30),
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
                                        Text(
                                          'Confirm Return',
                                          style: TextStyle(
                                            color: colors.onPrimary,
                                            fontSize: 16,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                        const SizedBox(width: 10),
                                        Icon(
                                          Icons.check_circle_outline_rounded,
                                          color: colors.onPrimary,
                                          size: 22,
                                        ),
                                      ],
                                    ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'You will earn 15 Community Points for this return',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: colors.outline,
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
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
