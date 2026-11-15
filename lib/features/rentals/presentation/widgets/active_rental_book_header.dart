import 'package:flutter/material.dart';

import '../../../../core/constants/app_network_images.dart';
import '../../../../core/utils/context_extensions.dart';

class ActiveRentalBookHeader extends StatelessWidget {
  final String bookImage;
  final String title;
  final String author;
  final List<String> categories;

  const ActiveRentalBookHeader({
    super.key,
    this.bookImage = AppNetworkImages.bookAtomicHabitsAlt,
    this.title = 'Atomic Habits',
    this.author = 'James Clear',
    this.categories = const ['Self-Help', 'Productivity'],
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Column(
      children: [
        Container(
          width: 182,
          height: 272,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            boxShadow: const [
              BoxShadow(
                color: Color(0x33102A3A),
                blurRadius: 28,
                offset: Offset(0, 12),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.network(
                  bookImage,
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) {
                    return ColoredBox(
                      color: colors.surfaceContainerHighest,
                      child: Center(
                        child: Icon(
                          Icons.menu_book_rounded,
                          color: colors.primary,
                          size: 60,
                        ),
                      ),
                    );
                  },
                ),
                Positioned(
                  top: 10,
                  right: 10,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: colors.surface.withAlpha(235),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      'RENTAL COPY',
                      style: TextStyle(
                        color: colors.primary,
                        fontSize: 9,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.7,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),
        Text(
          title,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 32,
            height: 1.15,
            fontWeight: FontWeight.w800,
            color: colors.onSurface,
            letterSpacing: -0.6,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          author,
          style: TextStyle(fontSize: 17, color: colors.onSurfaceVariant),
        ),
        const SizedBox(height: 16),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 8,
          runSpacing: 8,
          children: categories
              .map((category) => RentalCategoryChip(label: category))
              .toList(),
        ),
      ],
    );
  }
}

class RentalCategoryChip extends StatelessWidget {
  final String label;

  const RentalCategoryChip({super.key, required this.label});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Chip(
      label: Text(
        label,
        style: TextStyle(
          color: colors.onPrimaryContainer,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
      backgroundColor: colors.primaryContainer,
      side: BorderSide.none,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      visualDensity: VisualDensity.compact,
    );
  }
}
