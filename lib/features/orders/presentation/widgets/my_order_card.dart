import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/utils/context_extensions.dart';
import '../../domain/models/user_order.dart';
import 'order_status_badge.dart';

/// Summary card rendering any [UserOrder] (purchase, rental, mixed, or membership).
class MyOrderCard extends StatelessWidget {
  final UserOrder order;
  final VoidCallback onTap;

  const MyOrderCard({
    super.key,
    required this.order,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final firstItem = order.items.isNotEmpty ? order.items.first : null;
    final isMultiBook =
        order.category != OrderCategory.membership && order.items.length > 1;
    final headline = isMultiBook
        ? _multiBookHeadline(order)
        : (firstItem?.title ?? 'Order #${order.orderNo}');
    final subtitleText = isMultiBook
        ? order.items
            .map((item) => item.title.trim())
            .where((t) => t.isNotEmpty)
            .join(', ')
        : (firstItem?.subtitle ?? '');
    final dateText = order.createdAt != null
        ? DateFormat('dd MMM yyyy').format(order.createdAt!)
        : null;

    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      color: colors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: colors.outlineVariant.withAlpha(80)),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '#${order.orderNo}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                        color: colors.onSurface,
                      ),
                    ),
                  ),
                  if (dateText != null) ...[
                    Text(
                      dateText,
                      style: TextStyle(
                        fontSize: 12,
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(width: 8),
                  ],
                  OrderStatusBadge(
                    label: order.statusLabel,
                    bucket: order.lifecycleBucket,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  OrderThumbnail(order: order, firstItem: firstItem),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          headline,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: colors.onSurface,
                          ),
                        ),
                        if (subtitleText.isNotEmpty) ...[
                          const SizedBox(height: 3),
                          Text(
                            subtitleText,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12.5,
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                        ],
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: [
                            OrderCategoryBadge(category: order.category),
                            if (order.paymentMode.isNotEmpty)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: colors.surfaceContainerHighest
                                      .withValues(alpha: 0.65),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  order.paymentMode,
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: colors.onSurfaceVariant,
                                    fontWeight: FontWeight.w600,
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
              const SizedBox(height: 12),
              const Divider(height: 1),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    order.formattedTotal,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: colors.primary,
                    ),
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'View Details',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(width: 2),
                      Icon(
                        Icons.chevron_right_rounded,
                        size: 18,
                        color: colors.onSurfaceVariant,
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _multiBookHeadline(UserOrder order) {
    final count = order.items.length;
    final totalUnits = order.items.fold<int>(0, (sum, i) => sum + i.quantity);
    final base = switch (order.category) {
      OrderCategory.mixed => '$count Books (Buy & Rent)',
      OrderCategory.rental => '$count Books Rented',
      OrderCategory.purchase => '$count Books Ordered',
      OrderCategory.membership => '$count Memberships',
    };
    if (totalUnits > count) {
      return '$base • $totalUnits items';
    }
    return base;
  }
}
