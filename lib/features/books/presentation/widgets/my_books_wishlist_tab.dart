import 'package:flutter/material.dart';
import '../../../../core/utils/context_extensions.dart';
import 'my_books_glass_card.dart';
import 'my_books_models.dart';

class MyBooksWishlistTab extends StatelessWidget {
  final List<WishlistBook> books;
  final ValueChanged<WishlistBook> onRemove;
  final ValueChanged<WishlistBook> onMoveToCart;

  const MyBooksWishlistTab({
    super.key,
    required this.books,
    required this.onRemove,
    required this.onMoveToCart,
  });

  @override
  Widget build(BuildContext context) {
    if (books.isEmpty) {
      return const MyBooksEmptyWishlist();
    }

    return Column(
      key: const ValueKey('wishlist'),
      children: List<Widget>.generate(books.length, (index) {
        final WishlistBook book = books[index];

        return Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: MyBooksWishlistBookCard(
            book: book,
            onRemove: () => onRemove(book),
            onMoveToCart: () => onMoveToCart(book),
          ),
        );
      }),
    );
  }
}

class MyBooksWishlistBookCard extends StatelessWidget {
  final WishlistBook book;
  final VoidCallback onRemove;
  final VoidCallback onMoveToCart;

  const MyBooksWishlistBookCard({
    super.key,
    required this.book,
    required this.onRemove,
    required this.onMoveToCart,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return MyBooksGlassCard(
      padding: const EdgeInsets.all(14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          MyBooksBookImage(imageUrl: book.imageUrl, width: 92, height: 138),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        book.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: colors.onSurface,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: onRemove,
                      icon: Icon(Icons.favorite_rounded, color: colors.error),
                    ),
                  ],
                ),
                Text(
                  book.author,
                  style: TextStyle(
                    color: colors.onSurfaceVariant,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 7),
                if (book.rentPrice.isNotEmpty)
                  Text(
                    (book.numericRentPrice != null && book.numericRentPrice! > 0) ||
                            book.rentPrice.contains('/day')
                        ? 'Rent @ ${book.rentPrice}'
                        : 'Buy ${book.rentPrice}',
                    style: TextStyle(
                      color: colors.primary,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                const SizedBox(height: 14),
                DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [colors.primaryContainer, colors.primary],
                    ),
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: onMoveToCart,
                      borderRadius: BorderRadius.circular(11),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 10,
                        ),
                        child: Text(
                          'Move to Cart',
                          style: TextStyle(
                            color: colors.onPrimary,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class MyBooksEmptyWishlist extends StatelessWidget {
  const MyBooksEmptyWishlist({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 70),
        child: Column(
          children: [
            Icon(
              Icons.favorite_border_rounded,
              color: colors.primary,
              size: 70,
            ),
            const SizedBox(height: 16),
            Text(
              'Wishlist is empty',
              style: TextStyle(
                color: colors.onSurface,
                fontSize: 22,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Books you like will appear here.',
              style: TextStyle(color: colors.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }
}
