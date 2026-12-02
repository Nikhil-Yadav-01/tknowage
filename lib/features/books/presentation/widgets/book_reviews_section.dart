import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/navigation/app_navigator.dart';
import '../../../../core/utils/context_extensions.dart';
import '../../domain/models/book_review.dart';
import 'book_content_card.dart';
import 'book_network_image.dart';

class BookReviewsCard extends StatelessWidget {
  final VoidCallback? onWriteReviewTap;
  final List<BookReview>? reviews;
  final bool reviewsRequireAuth;

  const BookReviewsCard({
    super.key,
    this.onWriteReviewTap,
    this.reviews,
    this.reviewsRequireAuth = false,
  });

  void _openAllReviewsSheet(BuildContext context, List<BookReview> allReviews) {
    final colors = context.colors;
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      backgroundColor: context.theme.scaffoldBackgroundColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetContext) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.65,
        minChildSize: 0.4,
        maxChildSize: 0.9,
        builder: (_, scrollController) => Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 12, 12),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'All Reader Reviews (${allReviews.length})',
                      style: TextStyle(
                        color: colors.onSurface,
                        fontSize: 19,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => AppNavigator.pop(sheetContext),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView.separated(
                controller: scrollController,
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                itemCount: allReviews.length,
                separatorBuilder: (_, _) => const SizedBox(height: 18),
                itemBuilder: (_, index) =>
                    BookReviewItem(review: allReviews[index]),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final allReviews = reviews ?? const [];
    final displayReviews =
        allReviews.length > 3 ? allReviews.take(3).toList() : allReviews;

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
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              if (onWriteReviewTap != null)
                IconButton(
                  tooltip: 'Write a Review',
                  icon: Icon(Icons.rate_review_outlined, color: colors.primary),
                  onPressed: onWriteReviewTap,
                ),
              if (allReviews.length > 3)
                TextButton(
                  onPressed: () => _openAllReviewsSheet(context, allReviews),
                  child: Text('View all (${allReviews.length})'),
                ),
            ],
          ),
          const SizedBox(height: 16),
          if (displayReviews.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Text(
                reviewsRequireAuth
                    ? 'Sign in to read and write verified reader reviews.'
                    : 'No reviews yet for this title. Be the first to review!',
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
    final clampedRating = review.rating.clamp(0.0, 5.0);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: colors.surfaceContainerHigh,
            shape: BoxShape.circle,
          ),
          child: ClipOval(
            child: (avatarUrl != null && avatarUrl.isNotEmpty)
                ? BookNetworkImage(imageUrl: avatarUrl, iconSize: 22)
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
              const SizedBox(height: 5),
              Row(
                children: List.generate(5, (index) {
                  final starPos = index + 1;
                  final IconData icon;
                  if (clampedRating >= starPos) {
                    icon = Icons.star_rounded;
                  } else if (clampedRating >= starPos - 0.5) {
                    icon = Icons.star_half_rounded;
                  } else {
                    icon = Icons.star_border_rounded;
                  }
                  return Icon(
                    icon,
                    color: AppColors.star,
                    size: 17,
                  );
                }),
              ),
              const SizedBox(height: 6),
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
