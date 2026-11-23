import 'package:flutter/material.dart';
import '../../../../core/utils/app_formatters.dart';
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

    if (books.isEmpty) {
      return Column(
        key: const ValueKey('history'),
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 24),
            child: Center(
              child: Text(
                'No reading history yet.',
                style: TextStyle(
                  color: colors.outline,
                  fontSize: 14,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ),
          ),
        ],
      );
    }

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
        MyBooksHistorySummary(
          books: books,
          onDownloadStatement: onDownloadStatement,
        ),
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
                        AppFormatters.rupee(book.price),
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
  final List<HistoryBook> books;
  final VoidCallback onDownloadStatement;

  const MyBooksHistorySummary({
    super.key,
    required this.books,
    required this.onDownloadStatement,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final purchases = books.where((b) => b.type == HistoryType.purchase).length;
    final rentals = books.where((b) => b.type == HistoryType.rental).length;
    final totalSpent = books.fold<double>(
      0.0,
      (sum, b) {
        final sanitized = b.price.replaceAll(RegExp(r'[^\d.]'), '');
        return sum + (double.tryParse(sanitized) ?? 0.0);
      },
    );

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
          MyBooksSummaryRow(title: 'Purchases', value: '$purchases Books'),
          const SizedBox(height: 14),
          MyBooksSummaryRow(title: 'Rentals', value: '$rentals Books'),
          const Divider(height: 28),
          MyBooksSummaryRow(
            title: 'Total Spent',
            value: AppFormatters.rupee(totalSpent),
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
