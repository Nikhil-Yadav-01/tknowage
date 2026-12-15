import 'package:flutter/material.dart';
import '../../../../core/utils/app_formatters.dart';
import 'book_action_button_parts.dart';
import 'book_details_models.dart';

/// Controls whether [BookActionButtons] renders full-text responsive page
/// controls or compact icons-only controls for the scrolled bottom bar.
enum BookActionLayoutMode { inline, compactIcons }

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
  final BookActionLayoutMode layoutMode;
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
    this.layoutMode = BookActionLayoutMode.inline,
    required this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    if (!isInStock || (!isRentable && !isPurchasable)) {
      return OutOfStockBannerButton(isInStock: isInStock);
    }

    final bool busy = isAddingToCart || isBuying || isRenting;
    final bool effectiveRental =
        isRentable && (!isPurchasable || selectedIsRental);
    final double activeTotal = effectiveRental
        ? (rentPrice * rentDays * quantity) + (securityDeposit * quantity)
        : buyPrice * quantity;
    final String summaryText = effectiveRental
        ? 'Rent $rentDays days · Qty $quantity · ${AppFormatters.rupee(activeTotal)}'
        : 'Buy Qty $quantity · ${AppFormatters.rupee(activeTotal)}';

    final cartBtn = _buildTile(
      action: BookAction.cart,
      label: BookActionLabels.cartLabel(),
      isPrimary: false,
      isNeutralOutline: true,
      isLoading: isAddingToCart,
      busy: busy,
    );
    final buyBtn = isPurchasable
        ? _buildTile(
            action: BookAction.buy,
            label: BookActionLabels.buyLabel(buyPrice * quantity),
            isPrimary: !effectiveRental,
            isLoading: isBuying,
            busy: busy,
          )
        : null;
    final rentBtn = isRentable
        ? _buildTile(
            action: BookAction.rent,
            label: BookActionLabels.rentLabel(rentPrice, rentDays),
            isPrimary: effectiveRental,
            isLoading: isRenting,
            busy: busy,
          )
        : null;

    return LayoutBuilder(
      builder: (context, constraints) {
        final double width = constraints.maxWidth.isFinite
            ? constraints.maxWidth
            : MediaQuery.sizeOf(context).width;
        final bool isDesktop = width >= 760;

        if (layoutMode == BookActionLayoutMode.compactIcons) {
          return _buildCompactBar(isDesktop, summaryText, cartBtn, buyBtn, rentBtn);
        }
        if (width < 460) {
          return _buildCompactPhoneInline(effectiveRental, cartBtn, buyBtn, rentBtn);
        }
        return Row(
          children: [
            if (isDesktop) ...[
              Expanded(
                flex: 4,
                child: BookSelectedOptionSummary(summaryText: summaryText),
              ),
              const SizedBox(width: 18),
            ],
            Expanded(flex: 3, child: cartBtn),
            if (buyBtn != null) ...[
              const SizedBox(width: 10),
              Expanded(flex: isDesktop ? 3 : 4, child: buyBtn),
            ],
            if (rentBtn != null) ...[
              const SizedBox(width: 10),
              Expanded(flex: isDesktop ? 3 : 4, child: rentBtn),
            ],
          ],
        );
      },
    );
  }

  Widget _buildTile({
    required BookAction action,
    required String label,
    required bool isPrimary,
    bool isNeutralOutline = false,
    required bool isLoading,
    required bool busy,
  }) {
    final bool iconOnly = layoutMode == BookActionLayoutMode.compactIcons;
    return BookActionButtonTile(
      icon: BookActionLabels.iconFor(action, isPrimary: isPrimary),
      label: label,
      semanticLabel: label,
      isPrimary: isPrimary,
      isNeutralOutline: isNeutralOutline,
      isLoading: isLoading,
      busy: busy,
      iconOnly: iconOnly,
      height: iconOnly ? 50 : 52,
      onPressed: () => onAction(action),
    );
  }

  Widget _buildCompactPhoneInline(
    bool effectiveRental,
    Widget cartBtn,
    Widget? buyBtn,
    Widget? rentBtn,
  ) {
    final primaryBtn = effectiveRental ? (rentBtn ?? buyBtn!) : (buyBtn ?? rentBtn!);
    final secondaryBtn = (buyBtn != null && rentBtn != null)
        ? (effectiveRental ? buyBtn : rentBtn)
        : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        primaryBtn,
        const SizedBox(height: 10),
        if (secondaryBtn != null)
          Row(
            children: [
              Expanded(child: cartBtn),
              const SizedBox(width: 10),
              Expanded(child: secondaryBtn),
            ],
          )
        else
          cartBtn,
      ],
    );
  }

  Widget _buildCompactBar(
    bool isDesktop,
    String summaryText,
    Widget cartBtn,
    Widget? buyBtn,
    Widget? rentBtn,
  ) {
    Widget slot(Widget child, double w) =>
        isDesktop ? SizedBox(width: w, child: child) : Expanded(child: child);

    return Row(
      children: [
        if (isDesktop) ...[
          Expanded(child: BookSelectedOptionSummary(summaryText: summaryText)),
          const SizedBox(width: 18),
        ],
        slot(cartBtn, 64),
        if (buyBtn != null) ...[const SizedBox(width: 10), slot(buyBtn, 76)],
        if (rentBtn != null) ...[const SizedBox(width: 10), slot(rentBtn, 76)],
      ],
    );
  }
}
