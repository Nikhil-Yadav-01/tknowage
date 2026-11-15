import 'package:flutter/material.dart';
import '../../../../core/utils/context_extensions.dart';

class SmallGlassCard extends StatelessWidget {
  final IconData icon;
  final String text;

  const SmallGlassCard({super.key, required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final themeColors = context.appThemeColors;
    final isDark = context.theme.brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: themeColors.glassSurface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: themeColors.cardBorder),
        boxShadow: [
          BoxShadow(
            color: isDark ? Colors.black26 : const Color(0x1800658E),
            blurRadius: 16,
            offset: const Offset(0, 7),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: colors.primary, size: 19),
          const SizedBox(width: 6),
          Text(
            text,
            style: TextStyle(
              color: colors.onSurfaceVariant,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
