import 'package:flutter/material.dart';

import '../../../../core/utils/context_extensions.dart';
import '../../domain/models/cart_feed_data.dart';
import '../../domain/models/cart_item.dart';

/// Displays a prominent checkout-blocking banner when any cart item is out of
/// stock or exceeds available stock.
class CartStockBanner extends StatelessWidget {
  final CartFeedData cart;

  const CartStockBanner({
    super.key,
    required this.cart,
  });

  @override
  Widget build(BuildContext context) {
    if (!cart.hasStockIssue) return const SizedBox.shrink();

    final colors = context.colors;
    final outOfStock = cart.outOfStockItems;
    final hasOutOfStock = outOfStock.isNotEmpty;
    final affectedNames =
        cart.stockIssueItems.map((i) => i.title).take(2).join(', ');
    final extraCount = cart.stockIssueItems.length - 2;
    final affectedSuffix = extraCount > 0 ? ' +$extraCount more' : '';

    final title = hasOutOfStock
        ? 'Some items are out of stock'
        : 'Insufficient stock available';
    final subtitle = hasOutOfStock
        ? 'Remove unavailable items ($affectedNames$affectedSuffix) before proceeding to checkout.'
        : 'Reduce quantity for $affectedNames$affectedSuffix to match available stock.';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colors.errorContainer.withValues(alpha: 0.45),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: colors.error.withValues(alpha: 0.45),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.inventory_2_outlined,
            size: 20,
            color: colors.error,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: colors.error,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 12,
                    color: colors.onSurfaceVariant,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Compact stock status chip rendered on [CartItemCard].
class CartItemStockBadge extends StatelessWidget {
  final CartItem item;

  const CartItemStockBadge({
    super.key,
    required this.item,
  });

  @override
  Widget build(BuildContext context) {
    final stock = item.stockQuantity;
    if (stock == null) return const SizedBox.shrink();

    final colors = context.colors;
    if (item.isOutOfStock) {
      return _buildChip(
        label: 'Out of Stock',
        icon: Icons.error_outline_rounded,
        foreground: colors.error,
        background: colors.errorContainer.withValues(alpha: 0.45),
      );
    }

    if (item.exceedsAvailableStock) {
      return _buildChip(
        label: 'Only $stock left in stock',
        icon: Icons.warning_amber_rounded,
        foreground: colors.error,
        background: colors.errorContainer.withValues(alpha: 0.4),
      );
    }

    if (stock <= 3) {
      const warningColor = Color(0xFFD97706);
      return _buildChip(
        label: 'Only $stock left',
        icon: Icons.info_outline_rounded,
        foreground: warningColor,
        background: warningColor.withValues(alpha: 0.14),
      );
    }

    return const SizedBox.shrink();
  }

  Widget _buildChip({
    required String label,
    required IconData icon,
    required Color foreground,
    required Color background,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: foreground),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: foreground,
            ),
          ),
        ],
      ),
    );
  }
}
