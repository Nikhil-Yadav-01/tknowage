import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';

/// Centralized social authentication button for Google, Apple, etc.
class SocialAuthButton extends StatelessWidget {
  final Widget icon;
  final String text;
  final Color backgroundColor;
  final Color textColor;
  final Color? borderColor;
  final VoidCallback onPressed;

  const SocialAuthButton({
    super.key,
    required this.icon,
    required this.text,
    required this.backgroundColor,
    required this.textColor,
    required this.onPressed,
    this.borderColor,
  });

  factory SocialAuthButton.google({
    Key? key,
    required VoidCallback onPressed,
    String text = 'Continue with Google',
  }) {
    return SocialAuthButton(
      key: key,
      text: text,
      backgroundColor: Colors.white,
      textColor: AppColors.darkText,
      borderColor: const Color(0x80BDC8D1),
      onPressed: onPressed,
      icon: Container(
        width: 26,
        height: 26,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          border: Border.all(color: const Color(0xFFE4E9EE)),
        ),
        child: const Text(
          'G',
          style: TextStyle(
            color: Color(0xFF4285F4),
            fontSize: 17,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }

  factory SocialAuthButton.apple({
    Key? key,
    required VoidCallback onPressed,
    String text = 'Continue with Apple',
  }) {
    return SocialAuthButton(
      key: key,
      text: text,
      backgroundColor: const Color(0xFF2C3135),
      textColor: Colors.white,
      onPressed: onPressed,
      icon: const Icon(Icons.apple, color: Colors.white, size: 27),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          backgroundColor: backgroundColor,
          foregroundColor: textColor,
          side: BorderSide(color: borderColor ?? Colors.transparent),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            icon,
            const SizedBox(width: 12),
            Flexible(
              child: Text(
                text,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: textColor,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
