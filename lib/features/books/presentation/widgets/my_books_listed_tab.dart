import 'package:flutter/material.dart';
import '../../../../core/utils/app_formatters.dart';
import '../../../../core/utils/context_extensions.dart';
import 'listed_book_details_sheet.dart';
import 'my_books_glass_card.dart';
import 'my_books_models.dart';

class MyBooksListedTab extends StatelessWidget {
  final List<ListedBook> books;
  final ValueChanged<ListedBook> onTap;

  const MyBooksListedTab({
    super.key,
    required this.books,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Column(
      key: const ValueKey('listed'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Your Shared Library',
          style: TextStyle(
            color: colors.onSurface,
            fontSize: 25,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 16),
        if (books.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 20),
            child: Center(
              child: Text(
                'No books listed yet.',
                style: TextStyle(
                  color: colors.outline,
                  fontSize: 14,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ),
          )
        else
          LayoutBuilder(
            builder: (context, constraints) {
              final int columns = constraints.maxWidth >= 1050
                  ? 3
                  : constraints.maxWidth >= 680
                      ? 2
                      : 1;

              return GridView.builder(
                itemCount: books.length,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: columns,
                  crossAxisSpacing: 18,
                  mainAxisSpacing: 18,
                  mainAxisExtent: 205,
                ),
                itemBuilder: (context, index) {
                  final ListedBook book = books[index];

                  return MyBooksListedBookCard(
                    book: book,
                    onTap: () => onTap(book),
                  );
                },
              );
            },
          ),
      ],
    );
  }
}

class MyBooksListedBookCard extends StatelessWidget {
  final ListedBook book;
  final VoidCallback onTap;

  const MyBooksListedBookCard({
    super.key,
    required this.book,
    required this.onTap,
  });

  String _formatAmount(double value) =>
      value == value.roundToDouble()
          ? '₹${value.toInt()}'
          : '₹${value.toStringAsFixed(2)}';

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final (badgeColor, badgeText) = listedStatusBadgeColors(colors, book.type);
    final typeLabel = book.listingTypeLabel;
    final author = book.author?.trim() ?? '';
    final pricingParts = <String>[
      if (book.showSalePrice) 'Sale: ${_formatAmount(book.price!)}',
      if (book.showRentPrice) 'Rent: ${_formatAmount(book.rentPerDay!)}/day',
    ];

    return MyBooksGlassCard(
      padding: EdgeInsets.zero,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              MyBooksBookImage(imageUrl: book.imageUrl, width: 100, height: 160),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: badgeColor,
                            borderRadius: BorderRadius.circular(30),
                          ),
                          child: Text(
                            book.status.toUpperCase(),
                            style: TextStyle(
                              color: badgeText,
                              fontSize: 9,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                        if (typeLabel != null)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 9,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: colors.surfaceContainerHighest,
                              borderRadius: BorderRadius.circular(30),
                            ),
                            child: Text(
                              typeLabel.toUpperCase(),
                              style: TextStyle(
                                color: colors.onSurface,
                                fontSize: 9,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      book.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: colors.onSurface,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (author.isNotEmpty) ...[
                      const SizedBox(height: 3),
                      Text(
                        'by $author',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: colors.onSurfaceVariant,
                          fontSize: 12,
                        ),
                      ),
                    ],
                    if (pricingParts.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Text(
                        pricingParts.join('  •  '),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: colors.onSurface,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                    const Spacer(),
                    Text(
                      'Total Earned',
                      style: TextStyle(
                        color: colors.outline,
                        fontSize: 9,
                      ),
                    ),
                    Text(
                      AppFormatters.rupee(book.earned),
                      style: TextStyle(
                        color: colors.primary,
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
