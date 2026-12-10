import 'package:material_ui/material_ui.dart';

import '../../../../core/utils/context_extensions.dart';
import '../../../../shared/presentation/shells/kyc_step_shell.dart';

/// Shimmer loading skeleton matching [VerificationStatusScreen].
class VerificationStatusLoadingSkeleton extends StatelessWidget {
  const VerificationStatusLoadingSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final placeholderColor = colors.surfaceContainerHighest.withAlpha(120);

    return KycStepShell(
      title: 'T9A',
      maxWidth: 480,
      padding: const EdgeInsets.fromLTRB(20, 23, 20, 32),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Illustration circle shimmer
          Center(
            child: Container(
              width: 220,
              height: 220,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: placeholderColor,
              ),
            ),
          ),
          const SizedBox(height: 20),

          // Title shimmer
          Center(
            child: Container(
              width: 180,
              height: 28,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                color: placeholderColor,
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Description shimmer
          Center(
            child: Container(
              width: 320,
              height: 18,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(6),
                color: placeholderColor,
              ),
            ),
          ),
          const SizedBox(height: 8),
          Center(
            child: Container(
              width: 240,
              height: 18,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(6),
                color: placeholderColor,
              ),
            ),
          ),
          const SizedBox(height: 28),

          // Button shimmer
          Container(
            height: 54,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(13),
              color: placeholderColor,
            ),
          ),
          const SizedBox(height: 33),

          // Roadmap section shimmer
          Row(
            children: [
              Expanded(
                child: Container(
                  height: 120,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(13),
                    color: placeholderColor,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Container(
                  height: 120,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(13),
                    color: placeholderColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 27),

          // Activity card shimmer
          Container(
            height: 140,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              color: placeholderColor,
            ),
          ),
        ],
      ),
    );
  }
}
