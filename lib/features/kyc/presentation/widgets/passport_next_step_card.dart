import 'package:flutter/material.dart';
import '../../../../core/utils/context_extensions.dart';

class PassportNextStepCard extends StatelessWidget {
  const PassportNextStepCard({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final themeColors = context.appThemeColors;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: colors.outlineVariant.withValues(alpha: 0.35),
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0D000000),
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 24,
            backgroundColor: themeColors.badgeBackground,
            child: Icon(Icons.face_rounded, color: colors.primary, size: 27),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Next: Selfie Verification',
                  style: TextStyle(
                    color: colors.onSurface,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  "We'll use your camera to "
                  'confirm identity.',
                  style: TextStyle(
                    color: colors.onSurfaceVariant,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          Icon(Icons.lock_outline_rounded, color: colors.outlineVariant),
        ],
      ),
    );
  }
}
