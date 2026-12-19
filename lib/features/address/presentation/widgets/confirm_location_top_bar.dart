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
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _CircleButton(icon: Icons.arrow_back, onTap: onBack),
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
