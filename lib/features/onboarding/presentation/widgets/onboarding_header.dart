import 'package:flutter/material.dart';
import '../../../../core/utils/context_extensions.dart';

class OnboardingHeader extends StatelessWidget {
  final bool isLastPage;
  final VoidCallback onSkip;

  const OnboardingHeader({
    super.key,
    required this.isLastPage,
    required this.onSkip,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return SizedBox(
      height: 64,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'T9A',
            style: TextStyle(
              color: colors.primary,
              fontSize: 23,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.8,
            ),
          ),
          AnimatedOpacity(
            opacity: isLastPage ? 0 : 1,
            duration: const Duration(milliseconds: 300),
            child: IgnorePointer(
              ignoring: isLastPage,
              child: TextButton(
                onPressed: onSkip,
                child: Text(
                  'Skip',
                  style: TextStyle(
                    color: colors.onSurfaceVariant,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
