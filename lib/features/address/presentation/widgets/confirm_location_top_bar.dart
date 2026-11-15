import 'package:flutter/material.dart';
import '../../../../core/utils/context_extensions.dart';

class ConfirmLocationTopBar extends StatelessWidget {
  final VoidCallback onBack;
  final VoidCallback onAddLocation;

  const ConfirmLocationTopBar({
    super.key,
    required this.onBack,
    required this.onAddLocation,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final primary = colors.primary;
    final isDark = context.theme.brightness == Brightness.dark;

    return Container(
      height: 64,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: context.theme.scaffoldBackgroundColor.withAlpha(235),
        boxShadow: [
          BoxShadow(
            color: isDark ? Colors.black26 : const Color(0x12000000),
            blurRadius: 12,
          ),
        ],
      ),
      child: Row(
        children: [
          _CircleButton(icon: Icons.arrow_back, onTap: onBack),
          const SizedBox(width: 14),
          Expanded(
            child: Text(
              'Saved Addresses',
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: primary,
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          _CircleButton(
            icon: Icons.add_location_alt_outlined,
            onTap: onAddLocation,
          ),
        ],
      ),
    );
  }
}

class _CircleButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final double size;

  const _CircleButton({required this.icon, required this.onTap}) : size = 42;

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
          child: Icon(icon, color: colors.primary, size: 24),
        ),
      ),
    );
  }
}
