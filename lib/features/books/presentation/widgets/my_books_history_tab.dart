import 'package:flutter/material.dart';
import '../../../../core/utils/context_extensions.dart';
import 'my_books_glass_card.dart';
import 'my_books_models.dart';
import 'my_books_summary_card.dart';

class MyBooksHistoryTab extends StatelessWidget {
  final List<HistoryBook> books;
  final ValueChanged<HistoryBook> onTap;
  final ValueChanged<HistoryBook> onAction;
  final VoidCallback onDownloadStatement;

  const MyBooksHistoryTab({
    super.key,
    required this.books,
    required this.onTap,
    required this.onAction,
    required this.onDownloadStatement,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final Map<String, List<HistoryBook>> grouped = {};

    for (final HistoryBook book in books) {
      grouped.putIfAbsent(book.month, () => []);
      grouped[book.month]!.add(book);
    }

    return Column(
      key: const ValueKey('history'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ...grouped.entries.map((entry) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 26),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  entry.key.toUpperCase(),
                  style: TextStyle(
                    color: colors.outline,
                    fontSize: 11,
                    letterSpacing: 1.4,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 12),
                ...entry.value.map((book) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: MyBooksHistoryBookCard(
                      book: book,
                      onTap: () => onTap(book),
                      onAction: () => onAction(book),
                    ),
                  );
                }),
              ],
            ),
          );
        }),
        MyBooksHistorySummary(onDownloadStatement: onDownloadStatement),
      ],
    );
  }
}

class MyBooksHistoryBookCard extends StatelessWidget {
  final HistoryBook book;
  final VoidCallback onTap;
  final VoidCallback onAction;

  const MyBooksHistoryBookCard({
    super.key,
    required this.book,
    required this.onTap,
    required this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final bool purchased = book.type == HistoryType.purchase;

    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: MyBooksGlassCard(
        padding: const EdgeInsets.all(14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            MyBooksBookImage(imageUrl: book.imageUrl, width: 66, height: 98),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          book.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: colors.onSurface,
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        book.price,
                        style: TextStyle(
                          color: colors.primary,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(
                        Icons.calendar_today_outlined,
                        color: colors.outline,
                        size: 15,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        book.date,
                        style: TextStyle(color: colors.outline, fontSize: 11),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: purchased
                          ? colors.secondaryContainer.withValues(alpha: 0.35)
                          : colors.tertiaryContainer.withValues(alpha: 0.35),
                      borderRadius: BorderRadius.circular(30),
                    ),
                    child: Text(
                      purchased ? 'PURCHASE' : 'RENTAL',
                      style: TextStyle(
                        color: purchased
                            ? colors.onSecondaryContainer
                            : colors.onTertiaryContainer,
                        fontSize: 9,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.6,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              onPressed: onAction,
              icon: Icon(
                purchased ? Icons.download_rounded : Icons.restart_alt_rounded,
                color: colors.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class MyBooksHistorySummary extends StatelessWidget {
  final VoidCallback onDownloadStatement;

  const MyBooksHistorySummary({super.key, required this.onDownloadStatement});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return MyBooksGlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Summary',
            style: TextStyle(
              color: colors.onSurface,
              fontSize: 22,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 18),
          const MyBooksSummaryRow(title: 'Purchases', value: '12 Books'),
          const SizedBox(height: 14),
          const MyBooksSummaryRow(title: 'Rentals', value: '8 Books'),
          const Divider(height: 28),
          const MyBooksSummaryRow(
            title: 'Total Spent',
            value: '\$243.85',
            bold: true,
          ),
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: onDownloadStatement,
              style: ElevatedButton.styleFrom(
                backgroundColor: colors.primary,
                foregroundColor: colors.onPrimary,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: const Text(
                'Download Full Statement',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
