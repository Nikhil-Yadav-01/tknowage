import 'package:flutter/material.dart';
import '../../../../core/utils/app_formatters.dart';
import '../../../../core/utils/context_extensions.dart';
import 'book_details_models.dart';

/// Shared disabled CTA when a book is out of stock or has no order mode.
class OutOfStockBannerButton extends StatelessWidget {
  final bool isInStock;

  const OutOfStockBannerButton({super.key, required this.isInStock});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: ElevatedButton.icon(
        onPressed: null,
        icon: const Icon(Icons.inventory_2_outlined, size: 18),
        label: Text(
          !isInStock ? 'Currently Out of Stock' : 'Unavailable for Order',
          style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w700),
        ),
        style: ElevatedButton.styleFrom(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
    );
  }
}

/// Selected pricing summary displayed alongside desktop action buttons.
class BookSelectedOptionSummary extends StatelessWidget {
  final String summaryText;

  const BookSelectedOptionSummary({super.key, required this.summaryText});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'SELECTED OPTION',
          style: TextStyle(
            color: colors.onSurfaceVariant,
            fontSize: 10,
            letterSpacing: 1.3,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          summaryText,
          style: TextStyle(
            color: colors.onSurface,
            fontSize: 13.5,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

/// Unified action button rendering either full readable inline labels or
/// spacious icons-only controls for the scrolled bottom bar.
class BookActionButtonTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String semanticLabel;
  final bool isPrimary;
  final bool isNeutralOutline;
  final bool isLoading;
  final bool busy;
  final bool iconOnly;
  final double height;
  final VoidCallback onPressed;

  const BookActionButtonTile({
    super.key,
    required this.icon,
    required this.label,
    required this.semanticLabel,
    required this.isPrimary,
    this.isNeutralOutline = false,
    required this.isLoading,
    required this.busy,
    required this.iconOnly,
    this.height = 50,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final fg = isPrimary ? colors.onPrimary : colors.primary;
    final sideColor = isNeutralOutline
        ? colors.outlineVariant.withValues(alpha: 0.65)
        : colors.primary;
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(14),
    );

    final Widget content = isLoading
        ? SizedBox(
            width: 19,
            height: 19,
            child: CircularProgressIndicator(strokeWidth: 2, color: fg),
          )
        : iconOnly
            ? Icon(icon, size: 22, color: fg)
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icon, size: 18, color: fg),
                  const SizedBox(width: 7),
                  Flexible(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: fg,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ],
              );

    final Widget button = isPrimary
        ? ElevatedButton(
            onPressed: busy ? null : onPressed,
            style: ElevatedButton.styleFrom(
              backgroundColor: colors.primary,
              foregroundColor: colors.onPrimary,
              disabledBackgroundColor: colors.primary.withValues(alpha: 0.55),
              elevation: 4,
              shadowColor: colors.primary.withValues(alpha: 0.28),
              padding: EdgeInsets.symmetric(horizontal: iconOnly ? 12 : 14),
              shape: shape,
            ),
            child: content,
          )
        : OutlinedButton(
            onPressed: busy ? null : onPressed,
            style: OutlinedButton.styleFrom(
              foregroundColor: colors.primary,
              side: BorderSide(color: sideColor, width: 1.25),
              padding: EdgeInsets.symmetric(horizontal: iconOnly ? 12 : 14),
              shape: shape,
            ),
            child: content,
          );

    return Semantics(
      button: true,
      label: semanticLabel,
      child: Tooltip(
        message: semanticLabel,
        child: SizedBox(height: height, child: button),
      ),
    );
  }
}

/// Formats readable action labels shared across inline & tooltip states.
class BookActionLabels {
  const BookActionLabels._();

  static String cartLabel() => 'Add to Cart';

  static String buyLabel(double totalBuyPrice) =>
      'Buy @ ${AppFormatters.rupee(totalBuyPrice)}';

  static String rentLabel(double rentPrice, int rentDays) =>
      'Rent ${rentDays}d @ ${AppFormatters.rupee(rentPrice)}/d';

  static IconData iconFor(BookAction action, {bool isPrimary = false}) {
    switch (action) {
      case BookAction.cart:
        return Icons.add_shopping_cart_rounded;
      case BookAction.buy:
        return Icons.bolt_rounded;
      case BookAction.rent:
        return Icons.auto_stories_rounded;
    }
  }
}
