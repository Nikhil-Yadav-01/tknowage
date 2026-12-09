import 'package:flutter/material.dart';
import '../../../../core/utils/context_extensions.dart';
import '../../domain/models/scanned_book_order.dart';
import 'order_info_card.dart';

/// Displays book cover, title, author, condition, and amount for [order].
class VerifyBookSummaryCard extends StatelessWidget {
  final ScannedBookOrder order;

  const VerifyBookSummaryCard({
    super.key,
    required this.order,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colors.outlineVariant),
      ),
      child: Row(
        children: [
          BookCoverThumbnail(
            title: order.bookTitle,
            author: order.author,
            imageUrl: order.bookCoverUrl,
            width: 68,
            height: 92,
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  order.bookTitle,
                  style: TextStyle(
                    color: colors.onSurface,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  order.author,
                  style: TextStyle(
                    color: colors.onSurfaceVariant,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: colors.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: colors.outlineVariant),
                      ),
                      child: Text(
                        'Condition: ${order.condition}',
                        style: TextStyle(
                          color: colors.onSurfaceVariant,
                          fontSize: 11,
                        ),
                      ),
                    ),
                    Text(
                      order.formattedPrice,
                      style: TextStyle(
                        color: colors.primary,
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Renders structured order/copy metadata fields for verification before confirm.
class VerifyOrderMetadataCard extends StatelessWidget {
  final ScannedBookOrder order;

  const VerifyOrderMetadataCard({
    super.key,
    required this.order,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final divider = Divider(color: colors.outlineVariant, height: 16);

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colors.outlineVariant),
      ),
      child: Column(
        children: [
          OrderInfoRow(label: 'Order ID', value: order.orderId),
          divider,
          OrderInfoRow(
            label: 'Copy ID',
            value: order.copyId,
            isHighlighted: true,
          ),
          divider,
          OrderInfoRow(label: 'Customer', value: order.customerName),
          if (order.customerContact.isNotEmpty) ...[
            divider,
            OrderInfoRow(label: 'Contact', value: order.customerContact),
          ],
          divider,
          OrderInfoRow(label: 'Location', value: order.deliveryLocation),
          divider,
          Row(
            children: [
              SizedBox(
                width: 120,
                child: Text(
                  'Status',
                  style: TextStyle(
                    color: colors.onSurfaceVariant,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              StatusBadge(
                label: order.status.displayName,
                icon: Icons.check_circle_outline,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
