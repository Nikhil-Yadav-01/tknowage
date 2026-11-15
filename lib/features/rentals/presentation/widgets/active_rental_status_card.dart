import 'package:flutter/material.dart';

import '../../../../core/utils/context_extensions.dart';
import 'rental_section_card.dart';

class ActiveRentalStatusCard extends StatelessWidget {
  final String statusText;
  final String dueInText;
  final double progress;
  final String progressPercentage;
  final String startDate;
  final String dueDate;

  const ActiveRentalStatusCard({
    super.key,
    this.statusText = 'In Progress',
    this.dueInText = 'Due in 3 days',
    this.progress = 0.7,
    this.progressPercentage = '70% Complete',
    this.startDate = 'Started Oct 12',
    this.dueDate = 'Due Oct 26',
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return RentalSectionCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'CURRENT STATUS',
                  style: TextStyle(
                    color: colors.outline,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.8,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 11,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: colors.primaryContainer.withValues(alpha: 0.35),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.circle, size: 7, color: colors.primary),
                    const SizedBox(width: 6),
                    Text(
                      statusText,
                      style: TextStyle(
                        color: colors.primary,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Text(
            dueInText,
            style: TextStyle(
              color: colors.primary,
              fontSize: 27,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Rental Progress',
                  style: TextStyle(
                    color: colors.onSurfaceVariant,
                    fontSize: 13,
                  ),
                ),
              ),
              Text(
                progressPercentage,
                style: TextStyle(
                  color: colors.primary,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 10,
              backgroundColor: colors.surfaceContainer,
              valueColor: AlwaysStoppedAnimation<Color>(colors.primary),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: Text(
                  startDate,
                  style: TextStyle(fontSize: 12, color: colors.outline),
                ),
              ),
              Text(
                dueDate,
                style: TextStyle(fontSize: 12, color: colors.outline),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
