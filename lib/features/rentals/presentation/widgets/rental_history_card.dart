import 'package:flutter/material.dart';

import '../../../../core/utils/context_extensions.dart';
import 'rental_history_models.dart';

class RentalHistoryCard extends StatelessWidget {
  final RentalHistoryItem rental;
  final VoidCallback onTapDetails;

  const RentalHistoryCard({
    super.key,
    required this.rental,
    required this.onTapDetails,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final themeColors = context.appThemeColors;

    final status = rental.status;
    final isLate = status == 'Late';
    final isActive = status == 'Active';

    final Color statusColor = isLate
        ? colors.error
        : isActive
        ? colors.primary
        : colors.onSurfaceVariant;

    final Color statusBackground = isLate
        ? colors.errorContainer.withValues(alpha: 0.35)
        : isActive
        ? colors.primaryContainer.withValues(alpha: 0.35)
        : colors.surfaceContainer;

    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: themeColors.cardBorder),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0D000000),
            blurRadius: 20,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: IntrinsicHeight(
          child: Row(
            children: [
              if (isLate) Container(width: 4, color: colors.error),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.network(
                          rental.image,
                          width: 88,
                          height: 124,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) {
                            return Container(
                              width: 88,
                              height: 124,
                              color: colors.surfaceContainerHighest,
                              child: Icon(
                                Icons.menu_book,
                                color: colors.primary,
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              rental.title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 19,
                                fontWeight: FontWeight.bold,
                                color: colors.onSurface,
                              ),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              rental.author,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 13,
                                color: colors.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: statusBackground,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                status == 'Completed' ? 'Returned' : status,
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: statusColor,
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Icon(
                                  isLate
                                      ? Icons.warning_amber
                                      : isActive
                                      ? Icons.calendar_today
                                      : Icons.check_circle,
                                  size: 16,
                                  color: statusColor,
                                ),
                                const SizedBox(width: 5),
                                Expanded(
                                  child: Text(
                                    rental.description,
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: statusColor,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Expanded(
                                  child: Text.rich(
                                    TextSpan(
                                      children: [
                                        TextSpan(
                                          text: 'Total Cost: ',
                                          style: TextStyle(
                                            color: colors.onSurfaceVariant,
                                            fontSize: 11,
                                          ),
                                        ),
                                        TextSpan(
                                          text: rental.formattedCost,
                                          style: TextStyle(
                                            color: colors.onSurface,
                                            fontSize: 16,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                InkWell(
                                  onTap: onTapDetails,
                                  child: CircleAvatar(
                                    radius: 16,
                                    backgroundColor: colors.primaryContainer
                                        .withValues(alpha: 0.35),
                                    child: Icon(
                                      Icons.arrow_forward_ios,
                                      color: colors.primary,
                                      size: 14,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
