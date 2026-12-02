import 'package:flutter/material.dart';
import '../../../../core/utils/app_formatters.dart';
import '../../../../core/utils/context_extensions.dart';
import 'explore_models.dart';
import 'explore_network_image.dart';
import 'explore_section_header.dart';

class ExploreTrendingSection extends StatelessWidget {
  final List<ExploreBook> books;
  final VoidCallback onViewAllTap;
  final ValueChanged<ExploreBook> onBookTap;

  const ExploreTrendingSection({
    super.key,
    required this.books,
    required this.onViewAllTap,
    required this.onBookTap,
  });

  @override
  Widget build(BuildContext context) {
    if (books.isEmpty) return const SizedBox.shrink();

    final colors = context.colors;

    return Padding(
      padding: const EdgeInsets.only(top: 30),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: ExploreSectionHeader(
              title: 'Trending Near You',
              subtitle: 'What readers in your circle are renting',
              trailing: TextButton.icon(
                onPressed: onViewAllTap,
                iconAlignment: IconAlignment.end,
                icon: const Icon(Icons.arrow_forward_rounded, size: 18),
                label: const Text('View all'),
                style: TextButton.styleFrom(foregroundColor: colors.primary),
              ),
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 400,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: books.length,
              separatorBuilder: (context, index) {
                return const SizedBox(width: 16);
              },
              itemBuilder: (context, index) {
                final ExploreBook item = books[index];

                return ExploreTrendingBookCard(
                  item: item,
                  onTap: () => onBookTap(item),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class ExploreTrendingBookCard extends StatelessWidget {
  final ExploreBook item;
  final VoidCallback onTap;

  const ExploreTrendingBookCard({
    super.key,
    required this.item,
    required this.onTap,
  });

  String get _badgeLabel {
    if (item.isRentable && item.rentPrice.isNotEmpty) {
      return 'Rent @ ${item.rentPrice}';
    }
    if (item.isPurchasable) {
      return 'Buy ${AppFormatters.rupee(item.numericBuyPrice!)}';
    }
    if (item.rentPrice.isNotEmpty) {
      return 'Rent @ ${item.rentPrice}';
    }
    return '';
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final appThemeColors = context.appThemeColors;
    final String badgeText = _badgeLabel;
    final bool hasRating = item.rating.trim().isNotEmpty;
    final bool hasMeta = item.rentals.trim().isNotEmpty;

    return SizedBox(
      width: 238,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(18),
                  child: SizedBox(
                    width: 238,
                    height: 315,
                    child: ExploreNetworkImage(imageUrl: item.imageUrl),
                  ),
                ),
                if (badgeText.isNotEmpty)
                  Positioned(
                    top: 12,
                    right: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 11,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: appThemeColors.accentInfoBanner,
                        borderRadius: BorderRadius.circular(30),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x22000000),
                            blurRadius: 8,
                            offset: Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Text(
                        badgeText,
                        style: TextStyle(
                          color: appThemeColors.accentInfoText,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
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
                fontSize: 15,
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
                fontSize: 11,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 6),
            Row(
              children: [
                if (hasRating) ...[
                  Icon(Icons.star_rounded, color: colors.primary, size: 17),
                  const SizedBox(width: 3),
                  Text(
                    item.rating,
                    style: TextStyle(
                      color: colors.primary,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (hasMeta) ...[
                    const SizedBox(width: 7),
                    Text('\u2022', style: TextStyle(color: colors.outlineVariant)),
                    const SizedBox(width: 7),
                  ],
                ],
                if (hasMeta)
                  Expanded(
                    child: Text(
                      item.rentals,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: colors.onSurfaceVariant,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                if (item.isRentable && item.isPurchasable)
                  Text(
                    'Buy ${AppFormatters.rupee(item.numericBuyPrice!)}',
                    style: TextStyle(
                      color: colors.primary,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
