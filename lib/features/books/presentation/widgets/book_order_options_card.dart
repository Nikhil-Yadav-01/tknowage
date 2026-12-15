import 'package:flutter/material.dart';
import '../../../../core/utils/app_formatters.dart';
import '../../../../core/utils/context_extensions.dart';
import '../../domain/models/book_details.dart';
import 'book_content_card.dart';

/// Interactive option selector allowing users to pick Buy vs Rent mode,
/// rental duration, and quantity with live price calculation.
class BookOrderOptionsCard extends StatelessWidget {
  final BookDetails book;
  final bool isRental;
  final int quantity;
  final int rentDays;
  final ValueChanged<bool> onModeChanged;
  final ValueChanged<int> onQuantityChanged;
  final ValueChanged<int> onRentDaysChanged;

  const BookOrderOptionsCard({
    super.key,
    required this.book,
    required this.isRental,
    required this.quantity,
    required this.rentDays,
    required this.onModeChanged,
    required this.onQuantityChanged,
    required this.onRentDaysChanged,
  });

  static const List<int> _presetDays = [3, 7, 14, 30];

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final bool canRent = book.isRentable;
    final bool canBuy = book.isPurchasable;
    final int maxQty = book.stockQuantity > 0 ? book.stockQuantity : 1;

    final double baseSubtotal = isRental
        ? book.rentPrice * rentDays * quantity
        : book.buyPrice * quantity;
    final double depositTotal =
        isRental ? book.securityMoney * quantity : 0.0;
    final double estimatedTotal = baseSubtotal + depositTotal;

    return BookContentCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Choose Your Option',
                  style: TextStyle(
                    color: colors.onSurface,
                    fontSize: 21,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              _StockStatusBadge(stockQuantity: book.stockQuantity),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              if (canBuy)
                Expanded(
                  child: _ModeOptionTile(
                    title: 'Buy Book',
                    priceLabel: AppFormatters.rupee(book.buyPrice),
                    subtitle: 'Own forever',
                    icon: Icons.shopping_bag_outlined,
                    selected: !isRental || !canRent,
                    onTap: () => onModeChanged(false),
                  ),
                ),
              if (canBuy && canRent) const SizedBox(width: 12),
              if (canRent)
                Expanded(
                  child: _ModeOptionTile(
                    title: 'Rent Book',
                    priceLabel: '${AppFormatters.rupee(book.rentPrice)}/day',
                    subtitle: book.securityMoney > 0
                        ? '+${AppFormatters.rupee(book.securityMoney)} refundable'
                        : 'Flexible duration',
                    icon: Icons.auto_stories_outlined,
                    selected: isRental || !canBuy,
                    onTap: () => onModeChanged(true),
                  ),
                ),
            ],
          ),
          if (isRental && canRent) ...[
            const SizedBox(height: 18),
            Row(
              children: [
                Text(
                  'Rental Duration',
                  style: TextStyle(
                    color: colors.onSurface,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const Spacer(),
                _CompactStepper(
                  value: rentDays,
                  unitSuffix: 'd',
                  min: 1,
                  max: 90,
                  enabled: book.isInStock,
                  onChanged: onRentDaysChanged,
                ),
              ],
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _presetDays.map((days) {
                final selected = rentDays == days;
                return ChoiceChip(
                  label: Text('$days days'),
                  selected: selected,
                  onSelected: book.isInStock
                      ? (_) => onRentDaysChanged(days)
                      : null,
                  selectedColor: colors.primaryContainer,
                  labelStyle: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: selected
                        ? colors.onPrimaryContainer
                        : colors.onSurfaceVariant,
                  ),
                );
              }).toList(),
            ),
          ],
          const SizedBox(height: 16),
          Row(
            children: [
              Text(
                'Quantity',
                style: TextStyle(
                  color: colors.onSurface,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const Spacer(),
              _CompactStepper(
                value: quantity,
                min: 1,
                max: maxQty,
                enabled: book.isInStock,
                onChanged: onQuantityChanged,
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: colors.surfaceContainerHighest.withValues(alpha: 0.45),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        isRental && canRent
                            ? 'Rental ($rentDays days × $quantity)'
                            : 'Purchase ($quantity copy${quantity > 1 ? 's' : ''})',
                        style: TextStyle(
                          color: colors.onSurfaceVariant,
                          fontSize: 13,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      AppFormatters.rupee(baseSubtotal),
                      style: TextStyle(
                        color: colors.onSurface,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                if (depositTotal > 0) ...[
                  const SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          'Refundable Security Deposit',
                          style: TextStyle(
                            color: colors.onSurfaceVariant,
                            fontSize: 13,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        AppFormatters.rupee(depositTotal),
                        style: TextStyle(
                          color: colors.onSurface,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ],
                Divider(
                  height: 18,
                  color: colors.outlineVariant.withValues(alpha: 0.45),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        'Estimated Total',
                        style: TextStyle(
                          color: colors.onSurface,
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      AppFormatters.rupee(estimatedTotal),
                      style: TextStyle(
                        color: colors.primary,
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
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

class _StockStatusBadge extends StatelessWidget {
  final int stockQuantity;

  const _StockStatusBadge({required this.stockQuantity});

  @override
  Widget build(BuildContext context) {
    final bool inStock = stockQuantity > 0;
    final bool lowStock = inStock && stockQuantity <= 3;
    final Color bg = !inStock
        ? const Color(0xFFFEE2E2)
        : (lowStock ? const Color(0xFFFEF3C7) : const Color(0xFFDCFCE7));
    final Color fg = !inStock
        ? const Color(0xFFB91C1C)
        : (lowStock ? const Color(0xFFB45309) : const Color(0xFF15803D));
    final String label = !inStock
        ? 'Out of Stock'
        : (lowStock ? 'Only $stockQuantity left' : '$stockQuantity in stock');

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        label,
        style: TextStyle(color: fg, fontSize: 11, fontWeight: FontWeight.w700),
      ),
    );
  }
}

class _ModeOptionTile extends StatelessWidget {
  final String title;
  final String priceLabel;
  final String subtitle;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const _ModeOptionTile({
    required this.title,
    required this.priceLabel,
    required this.subtitle,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: selected
              ? colors.primaryContainer.withValues(alpha: 0.28)
              : colors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected
                ? colors.primary
                : colors.outlineVariant.withValues(alpha: 0.5),
            width: selected ? 1.8 : 1.0,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  icon,
                  size: 18,
                  color: selected ? colors.primary : colors.onSurfaceVariant,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: colors.onSurface,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              priceLabel,
              style: TextStyle(
                color: selected ? colors.primary : colors.onSurface,
                fontSize: 18,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              subtitle,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(color: colors.onSurfaceVariant, fontSize: 11),
            ),
          ],
        ),
      ),
    );
  }
}

class _CompactStepper extends StatelessWidget {
  final int value;
  final int min;
  final int max;
  final String unitSuffix;
  final bool enabled;
  final ValueChanged<int> onChanged;

  const _CompactStepper({
    required this.value,
    required this.min,
    required this.max,
    this.unitSuffix = '',
    this.enabled = true,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colors.outlineVariant.withValues(alpha: 0.6)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            constraints: const BoxConstraints.tightFor(width: 34, height: 34),
            padding: EdgeInsets.zero,
            onPressed: enabled && value > min ? () => onChanged(value - 1) : null,
            icon: const Icon(Icons.remove_rounded, size: 18),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Text(
              '$value$unitSuffix',
              style: TextStyle(
                color: colors.onSurface,
                fontSize: 14,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          IconButton(
            constraints: const BoxConstraints.tightFor(width: 34, height: 34),
            padding: EdgeInsets.zero,
            onPressed: enabled && value < max ? () => onChanged(value + 1) : null,
            icon: const Icon(Icons.add_rounded, size: 18),
          ),
        ],
      ),
    );
  }
}
