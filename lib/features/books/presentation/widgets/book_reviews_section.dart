import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/context_extensions.dart';
import 'book_content_card.dart';
import 'book_network_image.dart';

class BookReviewsCard extends StatelessWidget {
  final VoidCallback onSeeAllTap;

  const BookReviewsCard({super.key, required this.onSeeAllTap});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return BookContentCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Reader Reviews',
                  style: TextStyle(
                    color: colors.onSurface,
                    fontSize: 23,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              TextButton(onPressed: onSeeAllTap, child: const Text('See all')),
            ],
          ),
          const SizedBox(height: 20),
          const BookReviewItem(),
        ],
      ),
    );
  }
}

class BookReviewItem extends StatelessWidget {
  const BookReviewItem({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: colors.surfaceContainerHigh,
            shape: BoxShape.circle,
          ),
          child: const ClipOval(
            child: BookNetworkImage(
              imageUrl:
                  'https://lh3.googleusercontent.com/aida-public/AB6AXuAo_TDlFjcTmMnoQqPtMOOG9wvHi3xbdgIR7mTMopbC244bp-Y0_a05EETdLSwqSWqD19srWhCU-wt5awkTAa_vmNWtk0wUHS4konNYjlGKEMXCg0F69NZulexvku2mM6EZ2wzvm0KfeDUXCJiKztNOODwMoRC6fKyoBObXYJHWdR5SlNDqBGfEJcI0eh5hdnoSEBFIjW6S9Fc3iEYHTJ5JAP-rWpVpahEw3E0F3VZ8Vj138dyzA95aJA',
            ),
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Elena Rodriguez',
                      style: TextStyle(
                        color: colors.onSurface,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  Text(
                    '2 days ago',
                    style: TextStyle(color: colors.outline, fontSize: 11),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              const Row(
                children: [
                  Icon(Icons.star_rounded, color: AppColors.star, size: 17),
                  Icon(Icons.star_rounded, color: AppColors.star, size: 17),
                  Icon(Icons.star_rounded, color: AppColors.star, size: 17),
                  Icon(Icons.star_rounded, color: AppColors.star, size: 17),
                  Icon(Icons.star_rounded, color: AppColors.star, size: 17),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                'The 1% rule changed my perspective on progress. '
                'A must-read for anyone feeling stuck.',
                style: TextStyle(
                  color: colors.onSurfaceVariant,
                  fontSize: 14,
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
