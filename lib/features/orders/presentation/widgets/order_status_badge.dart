import 'package:flutter/material.dart';

import '../../../../core/utils/context_extensions.dart';
import '../../../books/presentation/widgets/book_network_image.dart';
import '../../domain/models/user_order.dart';

/// Color-coded category badge (`Purchase`, `Rental`, `Purchase & Rental`, `Membership`).
class OrderCategoryBadge extends StatelessWidget {
  final OrderCategory category;

  const OrderCategoryBadge({
    super.key,
    required this.category,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final (label, color) = switch (category) {
      OrderCategory.purchase => ('Purchase', colors.primary),
      OrderCategory.rental => ('Rental', colors.secondary),
      OrderCategory.mixed => ('Purchase & Rental', colors.tertiary),
      OrderCategory.membership => ('Membership', const Color(0xFF7C3AED)),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: color,
        ),
      ),
    );
  }
}

/// Color-coded order lifecycle status pill.
class OrderStatusBadge extends StatelessWidget {
  final String label;
  final OrderLifecycleBucket bucket;

  const OrderStatusBadge({
    super.key,
    required this.label,
    required this.bucket,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final Color tone = switch (bucket) {
      OrderLifecycleBucket.active => colors.primary,
      OrderLifecycleBucket.completed => const Color(0xFF16A34A),
      OrderLifecycleBucket.cancelled => colors.error,
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
      decoration: BoxDecoration(
        color: tone.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: tone,
        ),
      ),
    );
  }
}

/// Book cover or membership emblem thumbnail for [MyOrderCard].
class OrderThumbnail extends StatelessWidget {
  final UserOrder order;
  final UserOrderLineItem? firstItem;

  const OrderThumbnail({
    super.key,
    required this.order,
    required this.firstItem,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    if (order.category == OrderCategory.membership) {
      return Container(
        width: 52,
        height: 68,
        decoration: BoxDecoration(
          color: const Color(0xFF7C3AED).withValues(alpha: 0.14),
          borderRadius: BorderRadius.circular(10),
        ),
        child: const Icon(
          Icons.workspace_premium_rounded,
          color: Color(0xFF7C3AED),
          size: 28,
        ),
      );
    }
    if (order.items.length > 1) {
      return Container(
        width: 52,
        height: 68,
        decoration: BoxDecoration(
          color: colors.primaryContainer.withValues(alpha: 0.35),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Icon(
              Icons.library_books_rounded,
              color: colors.primary,
              size: 28,
            ),
            Positioned(
              right: 4,
              bottom: 4,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
                decoration: BoxDecoration(
                  color: colors.primary,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '${order.items.length}',
                  style: TextStyle(
                    color: colors.onPrimary,
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: SizedBox(
        width: 52,
        height: 68,
        child: BookNetworkImage(
          imageUrl: firstItem?.coverImageUrl ?? '',
          iconSize: 26,
        ),
      ),
    );
  }
}

/// Interactive line-item row displayed inside [OrderDetailsSheet].
class OrderLineItemTile extends StatelessWidget {
  final UserOrder order;
  final UserOrderLineItem item;
  final VoidCallback? onTap;

  const OrderLineItemTile({
    super.key,
    required this.order,
    required this.item,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(
        item.title,
        style: TextStyle(
          fontWeight: FontWeight.w700,
          color: colors.onSurface,
        ),
      ),
      subtitle: Text(
        [
          if (item.subtitle.isNotEmpty) item.subtitle,
          if (order.category != OrderCategory.membership) item.transactionLabel,
        ].join(' • '),
        style: TextStyle(fontSize: 12.5, color: colors.onSurfaceVariant),
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            item.formattedSubtotal,
            style: TextStyle(
              fontWeight: FontWeight.w700,
              color: colors.primary,
            ),
          ),
          if (onTap != null)
            Icon(Icons.chevron_right_rounded, color: colors.onSurfaceVariant),
        ],
      ),
      onTap: onTap,
    );
  }
}
