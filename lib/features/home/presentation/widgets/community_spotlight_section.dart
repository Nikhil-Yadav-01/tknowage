import 'package:flutter/material.dart';
import '../../../../core/utils/context_extensions.dart';
import 'home_models.dart';
import 'home_network_image.dart';
import 'home_section_header.dart';

class CommunitySpotlightSection extends StatelessWidget {
  final List<CommunityBook> books;
  final void Function(CommunityBook book) onAdd;

  const CommunitySpotlightSection({
    super.key,
    required this.books,
    required this.onAdd,
  });

  @override
  Widget build(BuildContext context) {
    if (books.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 28, 20, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionHeader(title: 'Community Listed'),
          const SizedBox(height: 14),
          ...List<Widget>.generate(books.length, (index) {
            final CommunityBook item = books[index];

            return Padding(
              padding: EdgeInsets.only(
                bottom: index == books.length - 1 ? 0 : 14,
              ),
              child: CommunityBookCard(item: item, onAdd: () => onAdd(item)),
            );
          }),
        ],
      ),
    );
  }
}

class CommunityBookCard extends StatelessWidget {
  final CommunityBook item;
  final VoidCallback onAdd;

  const CommunityBookCard({super.key, required this.item, required this.onAdd});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: colors.outlineVariant.withValues(alpha: 0.3)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0D000000),
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: SizedBox(
              width: 78,
              height: 112,
              child: HomeNetworkImage(imageUrl: item.imageUrl),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: colors.secondaryContainer,
                              borderRadius: BorderRadius.circular(5),
                            ),
                            child: Text(
                              'Community',
                              style: TextStyle(
                                color: colors.primary,
                                fontSize: 9,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            item.title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: colors.onSurface,
                              fontSize: 15,
                              height: 1.25,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            item.author,
                            style: TextStyle(
                              color: colors.onSurfaceVariant,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: onAdd,
                      icon: Icon(
                        Icons.add_circle_outline_rounded,
                        color: colors.primary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    CircleAvatar(
                      radius: 13,
                      backgroundColor: colors.primaryContainer,
                      child: Text(
                        item.initials,
                        style: TextStyle(
                          color: colors.onPrimaryContainer,
                          fontSize: 8,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const SizedBox(width: 7),
                    Expanded(
                      child: Text(
                        'Listed by ${item.owner}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: colors.onSurfaceVariant,
                          fontSize: 10,
                        ),
                      ),
                    ),
                    Text(
                      item.price,
                      style: TextStyle(
                        color: colors.primary,
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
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
