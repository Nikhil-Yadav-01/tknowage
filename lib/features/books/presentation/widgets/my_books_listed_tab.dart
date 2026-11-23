import 'package:flutter/material.dart';
import '../../../../core/utils/app_formatters.dart';
import '../../../../core/utils/context_extensions.dart';
import 'my_books_glass_card.dart';
import 'my_books_models.dart';

class MyBooksListedTab extends StatelessWidget {
  final List<ListedBook> books;
  final VoidCallback onViewAll;
  final ValueChanged<ListedBook> onMore;

  const MyBooksListedTab({
    super.key,
    required this.books,
    required this.onViewAll,
    required this.onMore,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Column(
      key: const ValueKey('listed'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Your Shared Library',
                style: TextStyle(
                  color: colors.onSurface,
                  fontSize: 25,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            TextButton.icon(
              onPressed: onViewAll,
              iconAlignment: IconAlignment.end,
              icon: const Icon(Icons.chevron_right_rounded, size: 18),
              label: const Text('View All'),
            ),
          ],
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
                mainAxisExtent: 230,
              ),
              itemBuilder: (context, index) {
                final ListedBook book = books[index];

                return MyBooksListedBookCard(
                  book: book,
                  onMore: () => onMore(book),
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
  final VoidCallback onMore;

  const MyBooksListedBookCard({
    super.key,
    required this.book,
    required this.onMore,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    Color badgeColor;
    Color badgeText;

    switch (book.type) {
      case ListingStatus.available:
        badgeColor = colors.secondaryContainer.withValues(alpha: 0.2);
        badgeText = colors.onSecondaryContainer;

      case ListingStatus.rentedOut:
        badgeColor = colors.primaryContainer.withValues(alpha: 0.2);
        badgeText = colors.primary;

      case ListingStatus.pending:
        badgeColor = colors.tertiaryContainer.withValues(alpha: 0.2);
        badgeText = colors.onTertiaryContainer;
    }

    return MyBooksGlassCard(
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
                const SizedBox(height: 7),
                Row(
                  children: [
                    Icon(
                      Icons.location_on_outlined,
                      color: colors.outline,
                      size: 15,
                    ),
                    const SizedBox(width: 3),
                    Expanded(
                      child: Text(
                        book.location,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(color: colors.outline, fontSize: 10),
                      ),
                    ),
                  ],
                ),
                const Spacer(),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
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
                              fontSize: 21,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: onMore,
                      style: IconButton.styleFrom(
                        backgroundColor: colors.surfaceContainerHigh,
                      ),
                      icon: Icon(
                        Icons.more_vert_rounded,
                        color: colors.primary,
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
