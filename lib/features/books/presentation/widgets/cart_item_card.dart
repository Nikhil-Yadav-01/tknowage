import 'package:flutter/material.dart';

import '../../../../core/utils/context_extensions.dart';
import '../../domain/models/cart_item.dart';
import 'book_network_image.dart';
import 'cart_stock_banner.dart';

class CartItemCard extends StatelessWidget {
  static const List<int> _presetRentalDays = [7, 14, 21, 30];

  final CartItem item;
  final bool isUpdating;
  final void Function(int delta) onQuantityChanged;
  final void Function(int days) onRentalDaysChanged;
  final VoidCallback onRemove;

  const CartItemCard({
    super.key,
    required this.item,
    this.isUpdating = false,
    required this.onQuantityChanged,
    required this.onRentalDaysChanged,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final dayOptions = <int>{
      ..._presetRentalDays,
      if (item.isRental && item.rentalDays > 0) item.rentalDays,
    }.toList()
      ..sort();

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      color: colors.surface,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(
          color: item.hasStockIssue
              ? colors.error.withValues(alpha: 0.5)
              : colors.outlineVariant.withAlpha(80),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: SizedBox(
                    width: 54,
                    height: 72,
                    child: BookNetworkImage(
                      imageUrl: item.coverImageUrl ?? '',
                      iconSize: 28,
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: colors.onSurface,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        item.author,
                        style: TextStyle(
                          color: colors.onSurfaceVariant,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: item.isRental
                                  ? colors.secondaryContainer.withAlpha(50)
                                  : colors.primaryContainer.withAlpha(50),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              item.typeLabel,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: item.isRental
                                    ? colors.secondary
                                    : colors.primary,
                              ),
                            ),
                          ),
                          CartItemStockBadge(item: item),
                        ],
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Remove',
                  onPressed: isUpdating ? null : onRemove,
                  icon: Icon(
                    Icons.close_rounded,
                    size: 20,
                    color: colors.onSurfaceVariant.withAlpha(160),
                  ),
                ),
              ],
            ),
            if (item.isRental) ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  Text(
                    'Rental Days:',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          for (final days in dayOptions) ...[
                            ChoiceChip(
                              label: Text('${days}d'),
                              selected: item.rentalDays == days,
                              visualDensity: VisualDensity.compact,
                              onSelected: item.isOutOfStock || isUpdating
                                  ? null
                                  : (selected) {
                                      if (selected && item.rentalDays != days) {
                                        onRentalDaysChanged(days);
                                      }
                                    },
                            ),
                            const SizedBox(width: 6),
                          ],
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 14),
            const Divider(height: 1),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.formattedItemTotal,
                      style: TextStyle(
                        color: colors.primary,
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                    Text(
                      item.formattedUnitPrice,
                      style: TextStyle(
                        color: colors.onSurfaceVariant,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
                Row(
                  children: [
                    IconButton(
                      iconSize: 20,
                      onPressed: isUpdating ? null : () => onQuantityChanged(-1),
                      icon: const Icon(Icons.remove_circle_outline),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Text(
                        '${item.quantity}',
                        style: TextStyle(
                          color: colors.onSurface,
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                    ),
                    IconButton(
                      iconSize: 20,
                      tooltip: item.canIncrementQuantity
                          ? 'Increase quantity'
                          : 'Maximum available stock reached',
                      onPressed: !isUpdating && item.canIncrementQuantity
                          ? () => onQuantityChanged(1)
                          : null,
                      icon: const Icon(Icons.add_circle_outline),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
