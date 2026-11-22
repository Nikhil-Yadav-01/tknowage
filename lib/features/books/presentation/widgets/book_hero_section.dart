import 'dart:ui';
import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_network_images.dart';
import '../../../../core/utils/context_extensions.dart';
import 'book_network_image.dart';

class BookHeroSection extends StatelessWidget {
  final String title;
  final String author;
  final String? coverImageUrl;

  const BookHeroSection({
    super.key,
    required this.title,
    required this.author,
    this.coverImageUrl,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final themeColors = context.appThemeColors;

    return LayoutBuilder(
      builder: (context, constraints) {
        final bool isDesktop = constraints.maxWidth >= 760;

        return Container(
          width: double.infinity,
          padding: EdgeInsets.symmetric(
            horizontal: isDesktop ? 48 : 24,
            vertical: 42,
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
                      child: BookCover(
                        width: 310,
                        height: 465,
                        imageUrl: coverImageUrl,
                      ),
                    ),
                    const SizedBox(width: 48),
                    Expanded(
                      child: BookInformation(
                        title: title,
                        author: author,
                        centered: false,
                      ),
                    ),
                  ],
                )
              else
                Column(
                  children: [
                    BookCover(width: 230, height: 345, imageUrl: coverImageUrl),
                    const SizedBox(height: 32),
                    BookInformation(
                      title: title,
                      author: author,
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

class BookCover extends StatelessWidget {
  final double width;
  final double height;
  final String? imageUrl;

  const BookCover({
    super.key,
    required this.width,
    required this.height,
    this.imageUrl,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(5),
          boxShadow: const [
            BoxShadow(
              color: Color(0x40000000),
              blurRadius: 30,
              offset: Offset(12, 18),
            ),
            BoxShadow(
              color: Color(0x1F000000),
              blurRadius: 8,
              offset: Offset(-4, 6),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(5),
          child: BookNetworkImage(
            imageUrl: (imageUrl != null && imageUrl!.isNotEmpty)
                ? imageUrl!
                : AppNetworkImages.bookAtomicHabits,
          ),
        ),
      ),
    );
  }
}

class BookInformation extends StatelessWidget {
  final String title;
  final String author;
  final bool centered;

  const BookInformation({
    super.key,
    required this.title,
    required this.author,
    required this.centered,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Column(
      crossAxisAlignment: centered
          ? CrossAxisAlignment.center
          : CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 7),
          decoration: BoxDecoration(
            color: colors.secondaryContainer.withValues(alpha: 0.2),
            borderRadius: BorderRadius.circular(30),
          ),
          child: Text(
            'Self-help',
            style: TextStyle(
              color: colors.onSecondaryContainer,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(height: 18),
        Text(
          title,
          textAlign: centered ? TextAlign.center : TextAlign.start,
          style: TextStyle(
            color: colors.onSurface,
            fontSize: 39,
            height: 1.15,
            letterSpacing: -0.7,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          author,
          textAlign: centered ? TextAlign.center : TextAlign.start,
          style: TextStyle(
            color: colors.onSurfaceVariant,
            fontSize: 22,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 22),
        Wrap(
          alignment: centered ? WrapAlignment.center : WrapAlignment.start,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 10,
          runSpacing: 10,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.star_rounded, color: AppColors.star),
                const SizedBox(width: 4),
                Text(
                  '4.9',
                  style: TextStyle(
                    color: colors.onSurface,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
            Text('|', style: TextStyle(color: colors.outlineVariant)),
            Text(
              '2.5k reviews',
              style: TextStyle(
                color: colors.onSurfaceVariant,
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
            Text('|', style: TextStyle(color: colors.outlineVariant)),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.verified_outlined, color: colors.primary, size: 19),
                const SizedBox(width: 5),
                Text(
                  'Community Listed',
                  style: TextStyle(
                    color: colors.primary,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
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
