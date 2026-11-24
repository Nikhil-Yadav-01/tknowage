import 'package:flutter/material.dart';
import '../../../../core/utils/app_formatters.dart';
import '../../../../core/utils/context_extensions.dart';
import 'explore_models.dart';
import 'explore_network_image.dart';
import 'explore_section_header.dart';

class ExploreAffordableSection extends StatelessWidget {
  final List<AffordableBook> books;
  final ValueChanged<AffordableBook> onBookTap;
  final ValueChanged<AffordableBook> onRentTap;
  final VoidCallback? onViewAllTap;

  const ExploreAffordableSection({
    super.key,
    required this.books,
    required this.onBookTap,
    required this.onRentTap,
    this.onViewAllTap,
  });

  @override
  Widget build(BuildContext context) {
    if (books.isEmpty) return const SizedBox.shrink();

    final colors = context.colors;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 30, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ExploreSectionHeader(
            title: 'Books Under ${AppFormatters.rupeeSymbol}49',
            subtitle: 'Pocket-friendly reads for your weekend',
            trailing: onViewAllTap != null
                ? TextButton.icon(
                    onPressed: onViewAllTap,
                    iconAlignment: IconAlignment.end,
                    icon: const Icon(Icons.arrow_forward_rounded, size: 18),
                    label: const Text('View all'),
                    style: TextButton.styleFrom(foregroundColor: colors.primary),
                  )
                : null,
          ),
          const SizedBox(height: 16),
          LayoutBuilder(
            builder: (context, constraints) {
              final int columns = constraints.maxWidth >= 1000
                  ? 5
                  : constraints.maxWidth >= 700
                  ? 4
                  : constraints.maxWidth >= 500
                  ? 3
                  : 2;

              return GridView.builder(
                itemCount: books.length,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: columns,
                  crossAxisSpacing: 14,
                  mainAxisSpacing: 18,
                  childAspectRatio: 0.54,
                ),
                itemBuilder: (context, index) {
                  final AffordableBook item = books[index];

                  return ExploreAffordableBookCard(
                    item: item,
                    onTap: () => onBookTap(item),
                    onRentTap: () => onRentTap(item),
                  );
                },
              );
            },
          ),
        ],
      ),
    );
  }
}

class ExploreAffordableBookCard extends StatelessWidget {
  final AffordableBook item;
  final VoidCallback onTap;
  final VoidCallback onRentTap;

  const ExploreAffordableBookCard({
    super.key,
    required this.item,
    required this.onTap,
    required this.onRentTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Stack(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: SizedBox.expand(
                    child: ExploreNetworkImage(imageUrl: item.imageUrl),
                  ),
                ),
                Positioned(
                  top: 9,
                  left: 9,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: colors.primaryContainer,
                      borderRadius: BorderRadius.circular(7),
                    ),
                    child: Text(
                      item.price,
                      style: TextStyle(
                        color: colors.onPrimaryContainer,
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
                Positioned(
                  left: 10,
                  right: 10,
                  bottom: 10,
                  child: SizedBox(
                    height: 34,
                    child: ElevatedButton(
                      onPressed: onRentTap,
                      style: ElevatedButton.styleFrom(
                        foregroundColor: colors.onPrimary,
                        backgroundColor: colors.primary,
                        elevation: 2,
                        padding: EdgeInsets.zero,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),
                      child: const Text(
                        'Rent Now',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            item.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: colors.onSurface,
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            item.author,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: colors.onSurfaceVariant, fontSize: 11),
          ),
        ],
      ),
    );
  }
}
