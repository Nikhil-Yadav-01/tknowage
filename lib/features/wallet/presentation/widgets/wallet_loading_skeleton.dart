import 'package:flutter/material.dart';
import '../../../../core/utils/context_extensions.dart';

/// Loading skeleton displayed while wallet data is loading.
class WalletLoadingSkeleton extends StatelessWidget {
  const WalletLoadingSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final placeholderColor = colors.surfaceContainerHighest.withAlpha(120);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Summary card skeleton
        Container(
          height: 180,
          decoration: BoxDecoration(
            color: placeholderColor,
            borderRadius: BorderRadius.circular(28),
          ),
        ),
        const SizedBox(height: 26),

        // Quick stats 2x2 grid skeleton
        for (int r = 0; r < 2; r++) ...[
          Row(
            children: [
              Expanded(
                child: Container(
                  height: 92,
                  decoration: BoxDecoration(
                    color: placeholderColor,
                    borderRadius: BorderRadius.circular(18),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Container(
                  height: 92,
                  decoration: BoxDecoration(
                    color: placeholderColor,
                    borderRadius: BorderRadius.circular(18),
                  ),
                ),
              ),
            ],
          ),
          if (r == 0) const SizedBox(height: 12),
        ],
        const SizedBox(height: 30),

        // Transaction header skeleton
        Container(
          width: 190,
          height: 24,
          decoration: BoxDecoration(
            color: placeholderColor,
            borderRadius: BorderRadius.circular(6),
          ),
        ),
        const SizedBox(height: 16),

        // Transaction rows skeletons
        ...List.generate(4, (index) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: Container(
              height: 72,
              decoration: BoxDecoration(
                color: placeholderColor,
                borderRadius: BorderRadius.circular(18),
              ),
            ),
          );
        }),
      ],
    );
  }
}
