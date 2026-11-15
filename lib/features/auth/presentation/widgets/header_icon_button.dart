import 'package:flutter/material.dart';
import '../../../../core/utils/context_extensions.dart';

class HeaderIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onPressed;

  const HeaderIconButton({
    required this.icon,
    required this.onPressed,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 40,
      height: 40,
      child: IconButton(
        onPressed: onPressed,
        icon: Icon(icon, color: context.colors.primary),
        style: IconButton.styleFrom(shape: const CircleBorder()),
      ),
    );
  }
}
