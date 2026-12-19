import 'package:flutter/material.dart';
import '../../../../core/utils/context_extensions.dart';
import 'my_books_discover_card.dart';
import 'my_books_glass_card.dart';
import 'my_books_models.dart';

class MyBooksActiveTab extends StatelessWidget {
  final List<ActiveBook> books;
  final ValueChanged<ActiveBook> onExtend;
  final ValueChanged<ActiveBook> onReturn;
  final ValueChanged<ActiveBook>? onBookTap;
  final VoidCallback onExploreTap;

  const MyBooksActiveTab({
    super.key,
    required this.books,
    required this.onExtend,
    required this.onReturn,
    this.onBookTap,
    required this.onExploreTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      key: const ValueKey('active'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (books.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 20),
            child: Center(
              child: Text(
                'No active rented books.',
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
                mainAxisExtent: 255,
              ),
              itemBuilder: (context, index) {
                final ActiveBook book = books[index];

                return MyBooksActiveBookCard(
                  book: book,
                  onTap: () => onBookTap?.call(book),
                  onExtend: () => onExtend(book),
                  onReturn: () => onReturn(book),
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

class MyBooksActiveBookCard extends StatelessWidget {
  final ActiveBook book;
  final VoidCallback onExtend;
  final VoidCallback onReturn;
  final VoidCallback? onTap;

  const MyBooksActiveBookCard({
    super.key,
    required this.book,
    required this.onExtend,
    required this.onReturn,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return MyBooksGlassCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        children: [
          Expanded(
            child: InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(10),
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
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(color: colors.outline, fontSize: 11),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Icon(
                              book.urgent
                                  ? Icons.priority_high_rounded
                                  : Icons.schedule_rounded,
                              color: book.urgent ? colors.error : colors.primary,
                              size: 16,
                            ),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                book.remainingText,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: book.urgent
                                      ? colors.error
                                      : colors.primary,
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const Spacer(),
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                'Rental Period',
                                style: TextStyle(
                                  color: colors.outline,
                                  fontSize: 10,
                                ),
                              ),
                            ),
                            Text(
                              '${(book.progress * 100).round()}%',
                              style: TextStyle(
                                color: colors.primary,
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(20),
                          child: LinearProgressIndicator(
                            value: book.progress,
                            minHeight: 5,
                            backgroundColor: colors.surfaceContainer,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              colors.primary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              // Hidden until server exposes an extend/renew rental endpoint.
              // Expanded(
              //   child: ElevatedButton(
              //     onPressed: onExtend,
              //     style: ElevatedButton.styleFrom(
              //       backgroundColor: colors.primary,
              //       foregroundColor: colors.onPrimary,
              //       shape: RoundedRectangleBorder(
              //         borderRadius: BorderRadius.circular(11),
              //       ),
              //     ),
              //     child: const Text(
              //       'Extend Rental',
              //       style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
              //     ),
              //   ),
              // ),
              // const SizedBox(width: 9),
              Expanded(
                child: OutlinedButton(
                  onPressed: onReturn,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: colors.primary,
                    side: BorderSide(color: colors.primary),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(11),
                    ),
                  ),
                  child: const Text(
                    'Return Book',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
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
