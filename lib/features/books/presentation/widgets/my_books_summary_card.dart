import 'package:flutter/material.dart';
import '../../../../core/utils/context_extensions.dart';
import 'my_books_glass_card.dart';
import 'my_books_models.dart';

class MyBooksSummaryCard extends StatelessWidget {
  final MyBooksTab selectedTab;
  final int wishlistCount;

  const MyBooksSummaryCard({
    super.key,
    required this.selectedTab,
    this.wishlistCount = 0,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    String firstTitle = 'Total Rented';
    String firstValue = '12';
    String secondTitle = 'Active';
    String secondValue = '2';

    if (selectedTab == MyBooksTab.listed) {
      firstTitle = 'Active Listings';
      firstValue = '12';
      secondTitle = 'Total Earnings';
      secondValue = '\$142.50';
    } else if (selectedTab == MyBooksTab.purchased) {
      firstTitle = 'Purchased';
      firstValue = '8';
      secondTitle = 'Lifetime Access';
      secondValue = '8';
    } else if (selectedTab == MyBooksTab.history) {
      firstTitle = 'Purchases';
      firstValue = '12';
      secondTitle = 'Rentals';
      secondValue = '8';
    } else if (selectedTab == MyBooksTab.wishlist) {
      firstTitle = 'Wishlist';
      firstValue = '$wishlistCount';
      secondTitle = 'Available';
      secondValue = '$wishlistCount';
    }

    return MyBooksGlassCard(
      child: Row(
        children: [
          Expanded(
            child: MyBooksSummaryItem(title: firstTitle, value: firstValue),
          ),
          Container(
            width: 1,
            height: 54,
            color: colors.outlineVariant.withValues(alpha: 0.45),
          ),
          Expanded(
            child: MyBooksSummaryItem(title: secondTitle, value: secondValue),
          ),
        ],
      ),
    );
  }
}

class MyBooksSummaryItem extends StatelessWidget {
  final String title;
  final String value;

  const MyBooksSummaryItem({
    super.key,
    required this.title,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Column(
      children: [
        Text(
          title.toUpperCase(),
          textAlign: TextAlign.center,
          style: TextStyle(
            color: colors.outline,
            fontSize: 10,
            letterSpacing: 1,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          value,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: colors.primary,
            fontSize: 27,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

class MyBooksSummaryRow extends StatelessWidget {
  final String title;
  final String value;
  final bool bold;

  const MyBooksSummaryRow({
    super.key,
    required this.title,
    required this.value,
    this.bold = false,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: TextStyle(
              color: bold ? colors.onSurface : colors.outline,
              fontSize: 14,
              fontWeight: bold ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ),
        Text(
          value,
          style: TextStyle(
            color: bold ? colors.primary : colors.onSurface,
            fontSize: 14,
            fontWeight: bold ? FontWeight.w700 : FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
