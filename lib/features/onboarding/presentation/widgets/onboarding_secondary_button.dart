import 'package:flutter/material.dart';
import '../../../../core/utils/context_extensions.dart';

class OnboardingSecondaryButton extends StatelessWidget {
  final String text;
  final VoidCallback onPressed;

  const OnboardingSecondaryButton({
    super.key,
    required this.text,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return SizedBox(
      width: double.infinity,
      height: 56,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          foregroundColor: colors.primary,
          backgroundColor: colors.primary.withAlpha(20),
          side: BorderSide(color: colors.primary.withAlpha(90), width: 1.2),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        child: Text(
          text,
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}
