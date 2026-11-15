import 'package:flutter/material.dart';
import '../../../../core/utils/context_extensions.dart';

class CommunityRewardCard extends StatelessWidget {
  const CommunityRewardCard({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: colors.primaryContainer.withValues(alpha: 0.09),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: colors.primaryContainer.withValues(alpha: 0.22),
        ),
      ),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            right: -18,
            bottom: -30,
            child: Transform.rotate(
              angle: 0.18,
              child: Icon(
                Icons.auto_stories_rounded,
                size: 115,
                color: colors.primary.withValues(alpha: 0.05),
              ),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.volunteer_activism_rounded,
                    color: colors.primary,
                    size: 23,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Sharing is Caring',
                    style: TextStyle(
                      color: colors.primary,
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 11),
              Text(
                'By returning your book on time, you are keeping the café\'s collective library alive. Another reader is already waiting to discover this story!',
                style: TextStyle(
                  color: colors.onSurfaceVariant,
                  fontSize: 14,
                  height: 1.55,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
