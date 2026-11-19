import 'package:flutter/material.dart';

import '../../../../core/utils/context_extensions.dart';

/// Shimmer loading skeleton tailored specifically for [BankSetupScreen].
class BankSetupLoadingSkeleton extends StatelessWidget {
  const BankSetupLoadingSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final placeholderColor = colors.surfaceContainerHighest.withAlpha(120);

    return SingleChildScrollView(
      physics: const NeverScrollableScrollPhysics(),
      child: Column(
        children: [
          const SizedBox(height: 20),
          // Illustration skeleton
          Container(
            width: 140,
            height: 140,
            decoration: BoxDecoration(
              color: placeholderColor,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(height: 25),
          // Badge skeleton
          Container(
            width: 180,
            height: 32,
            decoration: BoxDecoration(
              color: placeholderColor,
              borderRadius: BorderRadius.circular(16),
            ),
          ),
          const SizedBox(height: 22),
          // Title skeleton
          Container(
            width: 280,
            height: 28,
            decoration: BoxDecoration(
              color: placeholderColor,
              borderRadius: BorderRadius.circular(6),
            ),
          ),
          const SizedBox(height: 8),
          Container(
            width: 220,
            height: 28,
            decoration: BoxDecoration(
              color: placeholderColor,
              borderRadius: BorderRadius.circular(6),
            ),
          ),
          const SizedBox(height: 14),
          // Subtitle skeleton
          Container(
            width: double.infinity,
            height: 14,
            decoration: BoxDecoration(
              color: placeholderColor,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          const SizedBox(height: 6),
          Container(
            width: 260,
            height: 14,
            decoration: BoxDecoration(
              color: placeholderColor,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          const SizedBox(height: 25),
          // Benefit cards (2 items)
          ...List.generate(2, (index) {
            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: colors.outlineVariant.withAlpha(80)),
              ),
              child: Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: placeholderColor,
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 140,
                          height: 16,
                          decoration: BoxDecoration(
                            color: placeholderColor,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Container(
                          width: double.infinity,
                          height: 12,
                          decoration: BoxDecoration(
                            color: placeholderColor,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          }),
          const SizedBox(height: 32),
          // Action button skeleton
          Container(
            width: double.infinity,
            height: 52,
            decoration: BoxDecoration(
              color: placeholderColor,
              borderRadius: BorderRadius.circular(14),
            ),
          ),
        ],
      ),
    );
  }
}
