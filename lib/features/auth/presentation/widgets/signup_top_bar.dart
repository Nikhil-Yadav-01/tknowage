import 'package:flutter/material.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/utils/context_extensions.dart';
import 'header_icon_button.dart';

/// Ambient radial glow positioned behind the signup wizard.
class SignupBackgroundGlow extends StatelessWidget {
  const SignupBackgroundGlow({super.key});

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: -180,
      bottom: -220,
      child: Container(
        width: 520,
        height: 520,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [
              context.colors.primary.withAlpha(30),
              context.colors.primary.withAlpha(0),
            ],
          ),
        ),
      ),
    );
  }
}

/// Top navigation bar for the multi-step signup flow showing back button,
/// brand title, and current step counter.
class SignupTopBar extends StatelessWidget {
  final int currentStep;
  final int totalSteps;
  final bool showBack;
  final VoidCallback onBack;

  const SignupTopBar({
    required this.currentStep,
    required this.totalSteps,
    required this.showBack,
    required this.onBack,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isDark = context.theme.brightness == Brightness.dark;

    return Container(
      height: 64,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        color: context.theme.scaffoldBackgroundColor.withValues(alpha: 0.87),
        boxShadow: [
          BoxShadow(
            color: isDark ? Colors.black26 : const Color(0x0F00658E),
            blurRadius: 12,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          if (showBack)
            HeaderIconButton(icon: Icons.arrow_back_rounded, onPressed: onBack)
          else
            const SizedBox(width: 40),
          Expanded(
            child: Text(
              AppStrings.appName,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: colors.primary,
                fontSize: 24,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.6,
              ),
            ),
          ),
          SizedBox(
            width: 70,
            child: Text(
              AppStrings.stepCounter
                  .replaceFirst('{current}', '$currentStep')
                  .replaceFirst('{total}', '$totalSteps'),
              textAlign: TextAlign.end,
              style: TextStyle(
                color: colors.onSurfaceVariant,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
