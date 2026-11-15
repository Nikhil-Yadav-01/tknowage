import 'package:flutter/material.dart';

import '../../../../core/utils/context_extensions.dart';
import 'rental_section_card.dart';
import 'rental_timeline_models.dart';

class PastRentalTimelineCard extends StatelessWidget {
  final List<RentalTimelineItem> items;

  const PastRentalTimelineCard({super.key, required this.items});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return RentalSectionCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'TIMELINE',
            style: TextStyle(
              color: colors.outline,
              fontSize: 11,
              letterSpacing: 1.1,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 20),
          ...List<Widget>.generate(items.length, (index) {
            final RentalTimelineItem item = items[index];

            return RentalTimelineTile(
              item: item,
              showLine: index != items.length - 1,
            );
          }),
        ],
      ),
    );
  }
}

class RentalTimelineTile extends StatelessWidget {
  final RentalTimelineItem item;
  final bool showLine;

  const RentalTimelineTile({
    super.key,
    required this.item,
    required this.showLine,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final themeColors = context.appThemeColors;

    final Color indicatorColor = item.finalStep
        ? const Color(0xFF15803D)
        : colors.primary;

    final Color ringColor = item.finalStep
        ? themeColors.badgeBackground
        : colors.primaryContainer;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 22,
            child: Column(
              children: [
                Container(
                  width: 16,
                  height: 16,
                  decoration: BoxDecoration(
                    color: indicatorColor,
                    shape: BoxShape.circle,
                    border: Border.all(color: ringColor, width: 4),
                  ),
                ),
                if (showLine)
                  Expanded(
                    child: Container(
                      width: 2,
                      margin: const EdgeInsets.symmetric(vertical: 4),
                      color: colors.outlineVariant,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: showLine ? 24 : 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.title,
                    style: TextStyle(
                      color: colors.onSurface,
                      fontSize: 14,
                      fontWeight: item.finalStep
                          ? FontWeight.w700
                          : FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    item.subtitle,
                    style: TextStyle(
                      color: colors.outline,
                      fontSize: 11,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
