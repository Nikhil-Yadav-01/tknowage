import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/utils/context_extensions.dart';
import '../../domain/models/book_review.dart';
import 'book_content_card.dart';
import 'book_network_image.dart';
import 'write_review_bottom_sheet.dart';

class BookReviewsCard extends StatelessWidget {
  final VoidCallback onViewAllTap;
  final List<BookReview>? reviews;

  const BookReviewsCard({
    super.key,
    required this.onViewAllTap,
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
              IconButton(
                tooltip: 'Write a Review',
                icon: Icon(Icons.rate_review_outlined, color: colors.primary),
                onPressed: () {
                  showWriteReviewBottomSheet(
                    context,
                    bookTitle: 'this book',
                  );
                },
              ),
              TextButton(onPressed: onViewAllTap, child: const Text('View all')),
            ],
          ),
          const SizedBox(height: 20),
          if (displayReviews.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Text(
                'No reviews yet for this title.',
                style: TextStyle(
                  color: colors.outline,
                  fontSize: 14,
                  fontStyle: FontStyle.italic,
                ),
              ),
            )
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
  final BookReview review;

  const BookReviewItem({super.key, required this.review});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final authorName = review.authorName;
    final timeAgo = review.timeAgo;
    final reviewText = review.reviewText;
    final avatarUrl = review.avatarUrl;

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
            child: (avatarUrl != null && avatarUrl.isNotEmpty)
                ? BookNetworkImage(imageUrl: avatarUrl)
                : Center(
                    child: Text(
                      authorName.isNotEmpty ? authorName[0].toUpperCase() : '?',
                      style: TextStyle(
                        color: colors.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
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
