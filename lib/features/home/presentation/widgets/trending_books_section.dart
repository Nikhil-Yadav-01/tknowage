import 'package:flutter/material.dart';
import '../../../../core/utils/context_extensions.dart';
import 'home_models.dart';
import 'home_network_image.dart';
import 'home_section_header.dart';

class TrendingBooksSection extends StatelessWidget {
  final List<BookItem> books;
  final Set<int> favorites;
  final void Function(BookItem book) onBookTap;
  final void Function(int index) onFavoriteToggle;
  final VoidCallback onSeeAll;

  const TrendingBooksSection({
    super.key,
    required this.books,
    required this.favorites,
    required this.onBookTap,
    required this.onFavoriteToggle,
    required this.onSeeAll,
  });

  @override
  Widget build(BuildContext context) {
    if (books.isEmpty) return const SizedBox.shrink();

    final colors = context.colors;

    return Padding(
      padding: const EdgeInsets.only(top: 28),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: SectionHeader(
              title: 'Trending Near You',
              trailing: TextButton(
                onPressed: onSeeAll,
                child: Text(
                  'View All',
                  style: TextStyle(
                    color: colors.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 310,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              itemCount: books.length,
              separatorBuilder: (context, index) {
                return const SizedBox(width: 18);
              },
              itemBuilder: (context, index) {
                final BookItem item = books[index];
                final bool isFavorite = favorites.contains(index);

                return TrendingBookCard(
                  item: item,
                  isFavorite: isFavorite,
                  onBookTap: () => onBookTap(item),
                  onFavoriteTap: () => onFavoriteToggle(index),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class TrendingBookCard extends StatelessWidget {
  final BookItem item;
  final bool isFavorite;
  final VoidCallback onFavoriteTap;
  final VoidCallback onBookTap;

  const TrendingBookCard({
    super.key,
    required this.item,
    required this.isFavorite,
    required this.onFavoriteTap,
    required this.onBookTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return SizedBox(
      width: 178,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Stack(
            children: [
              GestureDetector(
                onTap: onBookTap,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(24),
                  child: SizedBox(
                    width: 178,
                    height: 244,
                    child: HomeNetworkImage(imageUrl: item.imageUrl),
                  ),
                ),
              ),
              Positioned(
                top: 12,
                right: 12,
                child: Material(
                  color: colors.surface.withValues(alpha: 0.92),
                  shape: const CircleBorder(),
                  child: InkWell(
                    onTap: onFavoriteTap,
                    customBorder: const CircleBorder(),
                    child: Padding(
                      padding: const EdgeInsets.all(8),
                      child: Icon(
                        isFavorite
                            ? Icons.favorite_rounded
                            : Icons.favorite_border_rounded,
                        color: isFavorite ? colors.error : colors.primary,
                        size: 20,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            item.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: colors.onSurface,
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            item.author,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: colors.onSurfaceVariant,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
