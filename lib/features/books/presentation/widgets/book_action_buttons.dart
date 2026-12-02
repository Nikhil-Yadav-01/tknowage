import 'package:flutter/material.dart';
import '../../../../core/utils/app_formatters.dart';
import '../../../../core/utils/context_extensions.dart';
import 'book_details_models.dart';

class BookActionButtons extends StatelessWidget {
  final double buyPrice;
  final double rentPrice;
  final double securityDeposit;
  final bool isRentable;
  final bool isPurchasable;
  final bool isInStock;
  final bool selectedIsRental;
  final int quantity;
  final int rentDays;
  final bool isAddingToCart;
  final bool isBuying;
  final bool isRenting;
  final ValueChanged<BookAction> onAction;

  const BookActionButtons({
    super.key,
    required this.buyPrice,
    required this.rentPrice,
    this.securityDeposit = 0.0,
    this.isRentable = true,
    this.isPurchasable = true,
    this.isInStock = true,
    this.selectedIsRental = false,
    this.quantity = 1,
    this.rentDays = 7,
    required this.isAddingToCart,
    required this.isBuying,
    required this.isRenting,
    required this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final bool busy = isAddingToCart || isBuying || isRenting;

    if (!isInStock || (!isRentable && !isPurchasable)) {
      return SizedBox(
        width: double.infinity,
        height: 52,
        child: ElevatedButton.icon(
          onPressed: null,
          icon: const Icon(Icons.inventory_2_outlined, size: 18),
          label: Text(
            !isInStock ? 'Currently Out of Stock' : 'Unavailable for Order',
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
          style: ElevatedButton.styleFrom(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
        ),
      );
    }

    final bool effectiveRental =
        isRentable && (!isPurchasable || selectedIsRental);
    final double activeTotal = effectiveRental
        ? (rentPrice * rentDays * quantity) + (securityDeposit * quantity)
        : buyPrice * quantity;
    final String summaryText = effectiveRental
        ? 'Rent $rentDays days · Qty $quantity · ${AppFormatters.rupee(activeTotal)}'
        : 'Buy Qty $quantity · ${AppFormatters.rupee(activeTotal)}';

    return LayoutBuilder(
      builder: (context, constraints) {
        final bool isDesktop = MediaQuery.sizeOf(context).width >= 760;

        return Row(
          mainAxisSize: MainAxisSize.max,
          children: [
            if (isDesktop) ...[
              Expanded(
                child: Column(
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
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 18),
            ],
            SizedBox(
              width: 62,
              height: 52,
              child: OutlinedButton(
                onPressed: busy ? null : () => onAction(BookAction.cart),
                style: OutlinedButton.styleFrom(
                  padding: EdgeInsets.zero,
                  side: BorderSide(
                    color: colors.outlineVariant.withValues(alpha: 0.65),
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: isAddingToCart
                    ? SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: colors.primary,
                        ),
                      )
                    : Column(
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.add_shopping_cart_rounded,
                            size: 20,
                            color: colors.primary,
                          ),
                          const SizedBox(height: 1),
                          Text(
                            'ADD',
                            style: TextStyle(
                              color: colors.primary,
                              fontSize: 9,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
              ),
            ),
            if (isPurchasable) ...[
              const SizedBox(width: 10),
              Expanded(
                flex: isRentable && effectiveRental ? 1 : 2,
                child: SizedBox(
                  height: 52,
                  child: effectiveRental && isRentable
                      ? OutlinedButton(
                          onPressed:
                              busy ? null : () => onAction(BookAction.buy),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: colors.primary,
                            side: BorderSide(color: colors.primary),
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          child: _BuyButtonContent(
                            isLoading: isBuying,
                            price: buyPrice * quantity,
                            loaderColor: colors.primary,
                          ),
                        )
                      : ElevatedButton(
                          onPressed:
                              busy ? null : () => onAction(BookAction.buy),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: colors.primary,
                            foregroundColor: colors.onPrimary,
                            elevation: 4,
                            shadowColor: colors.primary.withValues(alpha: 0.3),
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          child: _BuyButtonContent(
                            isLoading: isBuying,
                            price: buyPrice * quantity,
                            loaderColor: colors.onPrimary,
                          ),
                        ),
                ),
              ),
            ],
            if (isRentable) ...[
              const SizedBox(width: 10),
              Expanded(
                flex: effectiveRental || !isPurchasable ? 2 : 1,
                child: SizedBox(
                  height: 52,
                  child: !effectiveRental && isPurchasable
                      ? OutlinedButton(
                          onPressed:
                              busy ? null : () => onAction(BookAction.rent),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: colors.primary,
                            side: BorderSide(color: colors.primary),
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          child: _RentButtonContent(
                            isLoading: isRenting,
                            rentPrice: rentPrice,
                            rentDays: rentDays,
                            loaderColor: colors.primary,
                          ),
                        )
                      : ElevatedButton(
                          onPressed:
                              busy ? null : () => onAction(BookAction.rent),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: colors.primary,
                            foregroundColor: colors.onPrimary,
                            disabledBackgroundColor: colors.primary.withValues(
                              alpha: 0.6,
                            ),
                            elevation: 6,
                            shadowColor: colors.primary.withValues(alpha: 0.3),
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          child: _RentButtonContent(
                            isLoading: isRenting,
                            rentPrice: rentPrice,
                            rentDays: rentDays,
                            loaderColor: colors.onPrimary,
                          ),
                        ),
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}

class _BuyButtonContent extends StatelessWidget {
  final bool isLoading;
  final double price;
  final Color loaderColor;

  const _BuyButtonContent({
    required this.isLoading,
    required this.price,
    required this.loaderColor,
  });

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return SizedBox(
        width: 19,
        height: 19,
        child: CircularProgressIndicator(strokeWidth: 2, color: loaderColor),
      );
    }
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Text(
        'Buy @ ${AppFormatters.rupee(price)}',
        maxLines: 1,
        style: const TextStyle(fontWeight: FontWeight.w700),
      ),
    );
  }
}

class _RentButtonContent extends StatelessWidget {
  final bool isLoading;
  final double rentPrice;
  final int rentDays;
  final Color loaderColor;

  const _RentButtonContent({
    required this.isLoading,
    required this.rentPrice,
    required this.rentDays,
    required this.loaderColor,
  });

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return SizedBox(
        width: 19,
        height: 19,
        child: CircularProgressIndicator(strokeWidth: 2, color: loaderColor),
      );
    }
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Icon(Icons.auto_stories_rounded, size: 19),
        const SizedBox(width: 6),
        Flexible(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              'Rent $rentDays d @ ${AppFormatters.rupee(rentPrice)}/d',
              maxLines: 1,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
        ),
      ],
    );
  }
}
