import 'package:flutter/material.dart';
import '../../../../core/utils/context_extensions.dart';
import 'my_books_glass_card.dart';

class MyBooksDiscoverCard extends StatelessWidget {
  final VoidCallback onExploreTap;

  const MyBooksDiscoverCard({super.key, required this.onExploreTap});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return MyBooksGlassCard(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final bool horizontal = constraints.maxWidth >= 650;

          final Widget textContent = Column(
            crossAxisAlignment: horizontal
                ? CrossAxisAlignment.start
                : CrossAxisAlignment.center,
            children: [
              Text(
                'Discover your next read',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: colors.primary,
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Browse our curated collection of physical books at your local T9A caf\u00E9. Your reading history helps us suggest books you will love.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: colors.outline,
                  fontSize: 14,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 18),
              ElevatedButton(
                onPressed: onExploreTap,
                style: ElevatedButton.styleFrom(
                  backgroundColor: colors.primary,
                  foregroundColor: colors.onPrimary,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 15,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(30),
                  ),
                ),
                child: const Text(
                  'Explore Catalog',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ],
          );

          final Widget illustration = Container(
            width: 170,
            height: 170,
            decoration: BoxDecoration(
              color: colors.primaryContainer.withValues(alpha: 0.18),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.auto_stories_rounded,
              color: colors.primary,
              size: 78,
            ),
          );

          if (horizontal) {
            return Row(
              children: [
                Expanded(child: textContent),
                const SizedBox(width: 28),
                illustration,
              ],
            );
          }

          return Column(
            children: [textContent, const SizedBox(height: 26), illustration],
          );
        },
      ),
    );
  }
}
