import 'package:flutter/material.dart';
import '../../../../core/utils/context_extensions.dart';

class MapCircleButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final double size;
  final Color? iconColor;

  const MapCircleButton({
    super.key,
    required this.icon,
    required this.onTap,
    this.size = 42,
    this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Material(
      color: colors.surface.withAlpha(240),
      shape: const CircleBorder(),
      elevation: 3,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: size,
          height: size,
          child: Icon(icon, color: iconColor ?? colors.primary, size: 24),
        ),
      ),
    );
  }
}
