import 'package:flutter/material.dart';
import '../../../../core/utils/app_formatters.dart';
import '../../../../core/utils/context_extensions.dart';
import '../../domain/models/my_books_feed_data.dart';
import 'my_books_glass_card.dart';
import 'my_books_models.dart';

class MyBooksSummaryCard extends StatelessWidget {
  final MyBooksFeedData? feed;
  final MyBooksTab selectedTab;
  final int wishlistCount;

  const MyBooksSummaryCard({
    super.key,
    this.feed,
    this.selectedTab = MyBooksTab.active,
    this.wishlistCount = 0,
  });

  static double _parseEarned(String earned) {
    final sanitized = earned.replaceAll(RegExp(r'[^\d.]'), '');
    return double.tryParse(sanitized) ?? 0.0;
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final currentTab = feed?.selectedTab ?? selectedTab;

    String firstTitle = 'Total Rented';
    String firstValue = '0';
    String secondTitle = 'Active';
    String secondValue = '0';

    if (feed != null) {
      final f = feed!;
      switch (currentTab) {
        case MyBooksTab.active:
          firstTitle = 'Active Rentals';
          firstValue = '${f.activeBooks.length}';
          secondTitle = 'Total Active';
          secondValue = '${f.activeBooks.length}';
        case MyBooksTab.listed:
          firstTitle = 'Active Listings';
          firstValue = '${f.listedBooks.length}';
          secondTitle = 'Total Earnings';
          final totalEarnings = f.listedBooks.fold<double>(
            0.0,
            (sum, b) => sum + _parseEarned(b.earned),
          );
          secondValue = AppFormatters.rupee(totalEarnings);
        case MyBooksTab.purchased:
          firstTitle = 'Purchased';
          firstValue = '${f.purchasedBooks.length}';
          secondTitle = 'Lifetime Access';
          secondValue = '${f.purchasedBooks.length}';
        case MyBooksTab.history:
          final purchases = f.historyBooks
              .where((b) => b.type == HistoryType.purchase)
              .length;
          final rentals = f.historyBooks
              .where((b) => b.type == HistoryType.rental)
              .length;
          firstTitle = 'Purchases';
          firstValue = '$purchases';
          secondTitle = 'Rentals';
          secondValue = '$rentals';
        case MyBooksTab.wishlist:
          firstTitle = 'Wishlist';
          firstValue = '${f.wishlistBooks.length}';
          secondTitle = 'Available';
          secondValue = '${f.wishlistBooks.length}';
      }
    } else {
      if (currentTab == MyBooksTab.listed) {
        firstTitle = 'Active Listings';
        firstValue = '0';
        secondTitle = 'Total Earnings';
        secondValue = AppFormatters.rupee(0);
      } else if (currentTab == MyBooksTab.wishlist) {
        firstTitle = 'Wishlist';
        firstValue = '$wishlistCount';
        secondTitle = 'Available';
        secondValue = '$wishlistCount';
      }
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
