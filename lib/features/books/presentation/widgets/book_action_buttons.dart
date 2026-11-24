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
    required this.isAddingToCart,
    required this.isBuying,
    required this.isRenting,
    required this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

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
                      'BOOK PRICING & OPTIONS',
                      style: TextStyle(
                        color: colors.onSurfaceVariant,
                        fontSize: 10,
                        letterSpacing: 1.3,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      isRentable && securityDeposit > 0
                          ? 'Refundable Deposit: ${AppFormatters.rupee(securityDeposit)}'
                          : 'Immediate Dispatch',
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
              width: 58,
              height: 52,
              child: OutlinedButton(
                onPressed: isAddingToCart
                    ? null
                    : () => onAction(BookAction.cart),
                style: OutlinedButton.styleFrom(
                  padding: EdgeInsets.zero,
                  side: BorderSide(
                    color: colors.outlineVariant.withValues(alpha: 0.55),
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
                            Icons.shopping_cart_outlined,
                            size: 20,
                            color: colors.onSurfaceVariant,
                          ),
                          const SizedBox(height: 1),
                          Text(
                            'ADD',
                            style: TextStyle(
                              color: colors.onSurfaceVariant,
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
                flex: isRentable ? 1 : 2,
                child: SizedBox(
                  height: 52,
                  child: OutlinedButton(
                    onPressed: isBuying ? null : () => onAction(BookAction.buy),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: colors.primary,
                      side: BorderSide(color: colors.primary),
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: isBuying
                        ? SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: colors.primary,
                            ),
                          )
                        : FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              'Buy @ ${AppFormatters.rupee(buyPrice)}',
                              maxLines: 1,
                              style: const TextStyle(fontWeight: FontWeight.w700),
                            ),
                          ),
                  ),
                ),
              ),
            ],
            if (isRentable) ...[
              const SizedBox(width: 10),
              Expanded(
                flex: isPurchasable ? 2 : 3,
                child: SizedBox(
                  height: 52,
                  child: ElevatedButton(
                    onPressed: isRenting ? null : () => onAction(BookAction.rent),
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
                    child: isRenting
                        ? SizedBox(
                            width: 19,
                            height: 19,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: colors.onPrimary,
                            ),
                          )
                        : Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.auto_stories_rounded, size: 20),
                              const SizedBox(width: 7),
                              Flexible(
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(
                                    securityDeposit > 0
                                        ? 'Rent @ ${AppFormatters.rupee(rentPrice)}/day'
                                        : 'Rent @ ${AppFormatters.rupee(rentPrice)}/day',
                                    maxLines: 1,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ),
                            ],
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
