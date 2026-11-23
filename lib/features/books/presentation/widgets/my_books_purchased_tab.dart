import 'package:flutter/material.dart';
import '../../../../core/utils/context_extensions.dart';
import 'my_books_discover_card.dart';
import 'my_books_glass_card.dart';
import 'my_books_models.dart';

class MyBooksPurchasedTab extends StatelessWidget {
  final List<PurchasedBook> books;
  final ValueChanged<PurchasedBook> onRead;
  final ValueChanged<PurchasedBook> onDownload;
  final VoidCallback onExploreTap;

  const MyBooksPurchasedTab({
    super.key,
    required this.books,
    required this.onRead,
    required this.onDownload,
    required this.onExploreTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      key: const ValueKey('purchased'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (books.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 20),
            child: Center(
              child: Text(
                'No purchased books yet.',
                style: TextStyle(
                  color: context.colors.outline,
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
                final PurchasedBook book = books[index];

                return MyBooksPurchasedBookCard(
                  book: book,
                  onRead: () => onRead(book),
                  onDownload: () => onDownload(book),
                );
              },
            );
          },
        ),
        const SizedBox(height: 28),
        MyBooksDiscoverCard(onExploreTap: onExploreTap),
      ],
    );
  }
}

class MyBooksPurchasedBookCard extends StatelessWidget {
  final PurchasedBook book;
  final VoidCallback onRead;
  final VoidCallback onDownload;

  const MyBooksPurchasedBookCard({
    super.key,
    required this.book,
    required this.onRead,
    required this.onDownload,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return MyBooksGlassCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        children: [
          Expanded(
            child: Row(
              children: [
                MyBooksBookImage(
                  imageUrl: book.imageUrl,
                  width: 92,
                  height: 138,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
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
                      const SizedBox(height: 4),
                      Text(
                        book.author,
                        style: TextStyle(color: colors.outline, fontSize: 11),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        book.purchasedOn,
                        style: TextStyle(
                          color: colors.primary,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const Spacer(),
                      Row(
                        children: [
                          Icon(
                            Icons.verified_outlined,
                            color: colors.primary,
                            size: 17,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            'Lifetime Access',
                            style: TextStyle(
                              color: colors.primary,
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: onRead,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: colors.primary,
                    foregroundColor: colors.onPrimary,
                  ),
                  child: const Text(
                    'Read Now',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ),
              const SizedBox(width: 9),
              Expanded(
                child: OutlinedButton(
                  onPressed: onDownload,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: colors.primary,
                    side: BorderSide(color: colors.primary),
                  ),
                  child: const Text(
                    'Download',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
