import 'package:flutter/material.dart';
import '../../../../core/utils/app_formatters.dart';
import '../../../../core/utils/context_extensions.dart';
import 'home_models.dart';
import 'home_network_image.dart';
import 'home_section_header.dart';

class AffordableReadsSection extends StatelessWidget {
  final List<AffordableBook> books;
  final void Function(AffordableBook book) onBookTap;
  final VoidCallback onFilterTap;

  const AffordableReadsSection({
    super.key,
    required this.books,
    required this.onBookTap,
    required this.onFilterTap,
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
              title: 'Rent Under ${AppFormatters.rupeeSymbol}49',
              trailing: IconButton(
                onPressed: onFilterTap,
                icon: Icon(Icons.tune_rounded, color: colors.primary),
              ),
            ),
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 248,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              scrollDirection: Axis.horizontal,
              itemCount: books.length,
              separatorBuilder: (context, index) {
                return const SizedBox(width: 14);
              },
              itemBuilder: (context, index) {
                return AffordableBookCard(
                  item: books[index],
                  onTap: () => onBookTap(books[index]),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class AffordableBookCard extends StatelessWidget {
  final AffordableBook item;
  final VoidCallback onTap;

  const AffordableBookCard({
    super.key,
    required this.item,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return SizedBox(
      width: 138,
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
                    width: 138,
                    height: 195,
                    child: HomeNetworkImage(imageUrl: item.imageUrl),
                  ),
                ),
                Positioned(
                  left: 9,
                  bottom: 9,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: colors.primaryContainer,
                      borderRadius: BorderRadius.circular(6),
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
              ],
            ),
            const SizedBox(height: 8),
            Text(
              item.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: colors.onSurface,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
