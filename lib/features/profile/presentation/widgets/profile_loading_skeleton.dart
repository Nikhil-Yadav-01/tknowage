import 'package:flutter/material.dart';
import '../../../../core/utils/context_extensions.dart';

/// Shimmer loading skeleton for the Profile screen.
class ProfileLoadingSkeleton extends StatelessWidget {
  const ProfileLoadingSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final placeholderColor = colors.surfaceContainerHighest.withAlpha(120);

    return SingleChildScrollView(
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
      child: Column(
        children: [
          // Header card skeleton
          Container(
            height: 140,
            decoration: BoxDecoration(
              color: placeholderColor,
              borderRadius: BorderRadius.circular(24),
            ),
          ),
          const SizedBox(height: 28),

          // Statistics card skeleton
          Container(
            height: 85,
            decoration: BoxDecoration(
              color: placeholderColor,
              borderRadius: BorderRadius.circular(20),
            ),
          ),
          const SizedBox(height: 24),

          // Account settings group skeleton
          Container(
            height: 220,
            decoration: BoxDecoration(
              color: placeholderColor,
              borderRadius: BorderRadius.circular(24),
            ),
          ),
          const SizedBox(height: 20),

          // Preferences group skeleton
          Container(
            height: 180,
            decoration: BoxDecoration(
              color: placeholderColor,
              borderRadius: BorderRadius.circular(24),
            ),
          ),
        ],
      ),
    );
  }
}
