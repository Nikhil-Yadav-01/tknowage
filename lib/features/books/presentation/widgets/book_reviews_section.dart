import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/context_extensions.dart';
import '../../domain/models/book_review.dart';
import 'book_content_card.dart';
import 'book_network_image.dart';

class BookReviewsCard extends StatelessWidget {
  final VoidCallback onSeeAllTap;
  final List<BookReview>? reviews;

  const BookReviewsCard({
    super.key,
    required this.onSeeAllTap,
    this.reviews,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final displayReviews = reviews ?? const [];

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
          if (displayReviews.isEmpty)
            const BookReviewItem()
          else
            ...List.generate(displayReviews.length, (index) {
              return Padding(
                padding: EdgeInsets.only(
                  bottom: index == displayReviews.length - 1 ? 0 : 16,
                ),
                child: BookReviewItem(review: displayReviews[index]),
              );
            }),
        ],
      ),
    );
  }
}

class BookReviewItem extends StatelessWidget {
  final BookReview? review;

  const BookReviewItem({super.key, this.review});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final authorName = review?.authorName ?? 'Elena Rodriguez';
    final timeAgo = review?.timeAgo ?? '2 days ago';
    final reviewText = review?.reviewText ??
        'The 1% rule changed my perspective on progress. '
        'A must-read for anyone feeling stuck.';
    final avatarUrl = review?.avatarUrl ??
        'https://lh3.googleusercontent.com/aida-public/AB6AXuAo_TDlFjcTmMnoQqPtMOOG9wvHi3xbdgIR7mTMopbC244bp-Y0_a05EETdLSwqSWqD19srWhCU-wt5awkTAa_vmNWtk0wUHS4konNYjlGKEMXCg0F69NZulexvku2mM6EZ2wzvm0KfeDUXCJiKztNOODwMoRC6fKyoBObXYJHWdR5SlNDqBGfEJcI0eh5hdnoSEBFIjW6S9Fc3iEYHTJ5JAP-rWpVpahEw3E0F3VZ8Vj138dyzA95aJA';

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
          child: ClipOval(
            child: BookNetworkImage(imageUrl: avatarUrl),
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
                      authorName,
                      style: TextStyle(
                        color: colors.onSurface,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  Text(
                    timeAgo,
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
                reviewText,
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
