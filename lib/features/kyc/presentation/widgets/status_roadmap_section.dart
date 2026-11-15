import 'package:flutter/material.dart';
import '../../../../core/utils/context_extensions.dart';

class StatusRoadmapSection extends StatelessWidget {
  const StatusRoadmapSection({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'STATUS ROADMAP',
          style: TextStyle(
            color: colors.outline,
            fontSize: 12,
            letterSpacing: 1.1,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 13),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _roadmapCard(
              context,
              'Verified',
              'Access to full marketplace features unlocked.',
              Icons.verified,
              colors.primary,
            ),
            const SizedBox(width: 12),
            _roadmapCard(
              context,
              'Rejected',
              'Information mismatch. Requires re-submission.',
              Icons.error_outline,
              colors.error,
            ),
          ],
        ),
      ],
    );
  }

  Widget _roadmapCard(
    BuildContext context,
    String title,
    String description,
    IconData icon,
    Color color,
  ) {
    final colors = context.colors;

    return Expanded(
      child: Container(
        constraints: const BoxConstraints(minHeight: 135),
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(13),
          border: Border(
            left: BorderSide(color: color, width: 4),
            top: BorderSide(
              color: colors.outlineVariant.withValues(alpha: 0.35),
            ),
            right: BorderSide(
              color: colors.outlineVariant.withValues(alpha: 0.35),
            ),
            bottom: BorderSide(
              color: colors.outlineVariant.withValues(alpha: 0.35),
            ),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(height: 7),
            Text(
              title,
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.bold,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 7),
            Text(
              description,
              style: TextStyle(
                color: colors.onSurfaceVariant,
                fontSize: 11,
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
