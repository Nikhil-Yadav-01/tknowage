import 'package:flutter/material.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/utils/context_extensions.dart';

class OtpSuccessOverlay extends StatelessWidget {
  final Animation<double> scale;
  final String? title;
  final String? message;

  const OtpSuccessOverlay({
    super.key,
    required this.scale,
    this.title,
    this.message,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final String displayTitle = title ?? AppStrings.otpVerifiedTitle;
    final String displayMessage = message ?? AppStrings.otpVerifiedSubtitle;

    return Positioned.fill(
      child: Container(
        color: colors.surface.withValues(alpha: 0.94),
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Center(
          child: ScaleTransition(
            scale: scale,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildSuccessIcon(context),
                const SizedBox(height: 32),
                Text(
                  displayTitle,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: colors.onSurface,
                    fontSize: 32,
                    height: 1.25,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: 280,
                  child: Text(
                    displayMessage,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: colors.onSurfaceVariant,
                      fontSize: 16,
                      height: 1.5,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSuccessIcon(BuildContext context) {
    final colors = context.colors;

    return Stack(
      alignment: Alignment.center,
      children: [
        Container(
          width: 128,
          height: 128,
          decoration: BoxDecoration(
            color: colors.primary.withAlpha(35),
            shape: BoxShape.circle,
          ),
        ),
        Container(
          width: 96,
          height: 96,
          decoration: BoxDecoration(
            color: colors.primary,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: colors.primary.withAlpha(80),
                blurRadius: 28,
                offset: const Offset(0, 12),
              ),
            ],
          ),
          child: Icon(
            Icons.check_circle_rounded,
            color: colors.onPrimary,
            size: 50,
          ),
        ),
      ],
    );
  }
}
