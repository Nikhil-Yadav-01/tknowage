import 'dart:ui';
import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/navigation/app_navigator.dart';
import '../../../../core/utils/context_extensions.dart';
import 'book_network_image.dart';

class BookHeroSection extends StatelessWidget {
  final String title;
  final String author;
  final String? coverImageUrl;
  final List<String> images;
  final String category;
  final double rating;
  final int reviewsCount;
  final bool reviewsRequireAuth;
  final String vendor;
  final String listingTypeName;
  final bool isInStock;

  const BookHeroSection({
    super.key,
    required this.title,
    required this.author,
    this.coverImageUrl,
    this.images = const [],
    this.category = '',
    this.rating = 0.0,
    this.reviewsCount = 0,
    this.reviewsRequireAuth = false,
    this.vendor = '',
    this.listingTypeName = '',
    this.isInStock = true,
  });

  List<String> get _galleryUrls {
    final urls = <String>[];
    final seen = <String>{};
    void addIfValid(String? raw) {
      final trimmed = raw?.trim() ?? '';
      if (trimmed.isNotEmpty && seen.add(trimmed)) {
        urls.add(trimmed);
      }
    }

    addIfValid(coverImageUrl);
    for (final img in images) {
      addIfValid(img);
    }
    return urls;
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final themeColors = context.appThemeColors;
    final galleryUrls = _galleryUrls;

    return LayoutBuilder(
      builder: (context, constraints) {
        final bool isDesktop = constraints.maxWidth >= 760;

        return Container(
          width: double.infinity,
          padding: EdgeInsets.symmetric(
            horizontal: isDesktop ? 44 : 20,
            vertical: 32,
          ),
          decoration: BoxDecoration(
            color: themeColors.glassSurface,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: themeColors.cardBorder),
          ),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned(
                top: -90,
                right: -80,
                child: GlowCircle(
                  color: colors.primaryContainer.withValues(alpha: 0.18),
                ),
              ),
              Positioned(
                left: -80,
                bottom: -90,
                child: GlowCircle(
                  color: colors.secondaryContainer.withValues(alpha: 0.16),
                ),
              ),
              if (isDesktop)
                Row(
                  children: [
                    Expanded(
                      child: BookCoverGallery(
                        width: 290,
                        height: 430,
                        imageUrls: galleryUrls,
                      ),
                    ),
                    const SizedBox(width: 44),
                    Expanded(
                      child: BookInformation(
                        title: title,
                        author: author,
                        category: category,
                        rating: rating,
                        reviewsCount: reviewsCount,
                        reviewsRequireAuth: reviewsRequireAuth,
                        vendor: vendor,
                        listingTypeName: listingTypeName,
                        isInStock: isInStock,
                        centered: false,
                      ),
                    ),
                  ],
                )
              else
                Column(
                  children: [
                    BookCoverGallery(
                      width: 220,
                      height: 325,
                      imageUrls: galleryUrls,
                    ),
                    const SizedBox(height: 28),
                    BookInformation(
                      title: title,
                      author: author,
                      category: category,
                      rating: rating,
                      reviewsCount: reviewsCount,
                      reviewsRequireAuth: reviewsRequireAuth,
                      vendor: vendor,
                      listingTypeName: listingTypeName,
                      isInStock: isInStock,
                      centered: true,
                    ),
                  ],
                ),
            ],
          ),
        );
      },
    );
  }
}

class BookCoverGallery extends StatefulWidget {
  final double width;
  final double height;
  final List<String> imageUrls;

  const BookCoverGallery({
    super.key,
    required this.width,
    required this.height,
    required this.imageUrls,
  });

  @override
  State<BookCoverGallery> createState() => _BookCoverGalleryState();
}

class _BookCoverGalleryState extends State<BookCoverGallery> {
  final PageController _pageController = PageController();
  int _activeIndex = 0;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _openLightbox(BuildContext context, String url) {
    if (url.isEmpty) return;
    showDialog<void>(
      context: context,
      builder: (dialogContext) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.all(16),
        child: Stack(
          alignment: Alignment.topRight,
          children: [
            InteractiveViewer(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: BookNetworkImage(imageUrl: url, iconSize: 72),
              ),
            ),
            IconButton(
              onPressed: () => AppNavigator.pop(dialogContext),
              style: IconButton.styleFrom(backgroundColor: Colors.black54),
              icon: const Icon(Icons.close_rounded, color: Colors.white),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final urls = widget.imageUrls;

    if (urls.length <= 1) {
      final singleUrl = urls.isNotEmpty ? urls.first : '';
      return Center(
        child: GestureDetector(
          onTap: singleUrl.isNotEmpty ? () => _openLightbox(context, singleUrl) : null,
          child: Container(
            width: widget.width,
            height: widget.height,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x38000000),
                  blurRadius: 26,
                  offset: Offset(10, 14),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: BookNetworkImage(imageUrl: singleUrl),
            ),
          ),
        ),
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            boxShadow: const [
              BoxShadow(
                color: Color(0x38000000),
                blurRadius: 26,
                offset: Offset(10, 14),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: PageView.builder(
              controller: _pageController,
              itemCount: urls.length,
              onPageChanged: (index) => setState(() => _activeIndex = index),
              itemBuilder: (context, index) => GestureDetector(
                onTap: () => _openLightbox(context, urls[index]),
                child: BookNetworkImage(imageUrl: urls[index]),
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(urls.length, (index) {
            final selected = index == _activeIndex;
            return GestureDetector(
              onTap: () => _pageController.animateToPage(
                index,
                duration: const Duration(milliseconds: 220),
                curve: Curves.easeOut,
              ),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                margin: const EdgeInsets.symmetric(horizontal: 4),
                width: selected ? 20 : 8,
                height: 8,
                decoration: BoxDecoration(
                  color: selected
                      ? colors.primary
                      : colors.outlineVariant.withValues(alpha: 0.6),
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            );
          }),
        ),
      ],
    );
  }
}

class BookInformation extends StatelessWidget {
  final String title;
  final String author;
  final String category;
  final double rating;
  final int reviewsCount;
  final bool reviewsRequireAuth;
  final String vendor;
  final String listingTypeName;
  final bool isInStock;
  final bool centered;

  const BookInformation({
    super.key,
    required this.title,
    required this.author,
    this.category = '',
    this.rating = 0.0,
    this.reviewsCount = 0,
    this.reviewsRequireAuth = false,
    this.vendor = '',
    this.listingTypeName = '',
    this.isInStock = true,
    required this.centered,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final cleanCategory = category.trim();
    final cleanType = listingTypeName.trim();
    final cleanVendor = vendor.trim();

    return Column(
      crossAxisAlignment:
          centered ? CrossAxisAlignment.center : CrossAxisAlignment.start,
      children: [
        if (cleanCategory.isNotEmpty || cleanType.isNotEmpty || !isInStock) ...[
          Wrap(
            alignment: centered ? WrapAlignment.center : WrapAlignment.start,
            spacing: 8,
            runSpacing: 8,
            children: [
              if (cleanCategory.isNotEmpty)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                  decoration: BoxDecoration(
                    color: colors.secondaryContainer.withValues(alpha: 0.28),
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: Text(
                    cleanCategory,
                    style: TextStyle(
                      color: colors.onSecondaryContainer,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              if (cleanType.isNotEmpty)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: colors.primaryContainer.withValues(alpha: 0.28),
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: Text(
                    cleanType,
                    style: TextStyle(
                      color: colors.primary,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              if (!isInStock)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFEE2E2),
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: const Text(
                    'Out of Stock',
                    style: TextStyle(
                      color: Color(0xFFB91C1C),
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),
        ],
        Text(
          title,
          textAlign: centered ? TextAlign.center : TextAlign.start,
          style: TextStyle(
            color: colors.onSurface,
            fontSize: 32,
            height: 1.16,
            letterSpacing: -0.6,
            fontWeight: FontWeight.w800,
          ),
        ),
        if (author.trim().isNotEmpty) ...[
          const SizedBox(height: 8),
          Text(
            author.trim(),
            textAlign: centered ? TextAlign.center : TextAlign.start,
            style: TextStyle(
              color: colors.onSurfaceVariant,
              fontSize: 19,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
        const SizedBox(height: 18),
        Wrap(
          alignment: centered ? WrapAlignment.center : WrapAlignment.start,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 10,
          runSpacing: 8,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  reviewsCount > 0 ? Icons.star_rounded : Icons.star_outline_rounded,
                  color: AppColors.star,
                  size: 20,
                ),
                const SizedBox(width: 4),
                Text(
                  reviewsCount > 0
                      ? '${rating.toStringAsFixed(1)} ($reviewsCount ${reviewsCount == 1 ? 'review' : 'reviews'})'
                      : (reviewsRequireAuth ? 'Sign in for reviews' : 'No reviews yet'),
                  style: TextStyle(
                    color: colors.onSurfaceVariant,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            if (cleanVendor.isNotEmpty) ...[
              Text('|', style: TextStyle(color: colors.outlineVariant)),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.storefront_outlined, color: colors.primary, size: 18),
                  const SizedBox(width: 5),
                  Text(
                    'Sold by $cleanVendor',
                    style: TextStyle(
                      color: colors.primary,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ],
    );
  }
}

class GlowCircle extends StatelessWidget {
  final Color color;

  const GlowCircle({super.key, required this.color});

  @override
  Widget build(BuildContext context) {
    return ImageFiltered(
      imageFilter: ImageFilter.blur(sigmaX: 40, sigmaY: 40),
      child: Container(
        width: 220,
        height: 220,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      ),
    );
  }
}
