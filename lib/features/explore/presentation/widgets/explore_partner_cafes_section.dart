import 'dart:ui';
import 'package:flutter/material.dart';
import '../../../../core/utils/context_extensions.dart';
import 'explore_models.dart';
import 'explore_network_image.dart';
import 'explore_section_header.dart';

class ExplorePartnerCafesSection extends StatelessWidget {
  final List<CafeItem> cafes;
  final ValueChanged<CafeItem> onCafeTap;
  final ValueChanged<CafeItem> onDirectionTap;

  const ExplorePartnerCafesSection({
    super.key,
    required this.cafes,
    required this.onCafeTap,
    required this.onDirectionTap,
  });

  @override
  Widget build(BuildContext context) {
    if (cafes.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 30, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const ExploreSectionHeader(
            title: 'Partner Book Caf\u00E9s',
            subtitle: 'Pick up or read at these cozy spots',
          ),
          const SizedBox(height: 16),
          ...List<Widget>.generate(cafes.length, (index) {
            final CafeItem item = cafes[index];

            return Padding(
              padding: EdgeInsets.only(
                bottom: index == cafes.length - 1 ? 0 : 18,
              ),
              child: ExplorePartnerCafeCard(
                item: item,
                onTap: () => onCafeTap(item),
                onDirectionTap: () => onDirectionTap(item),
              ),
            );
          }),
        ],
      ),
    );
  }
}

class ExplorePartnerCafeCard extends StatelessWidget {
  final CafeItem item;
  final VoidCallback onTap;
  final VoidCallback onDirectionTap;

  const ExplorePartnerCafeCard({
    super.key,
    required this.item,
    required this.onTap,
    required this.onDirectionTap,
  });

  @override
  Widget build(BuildContext context) {
    final appThemeColors = context.appThemeColors;

    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Material(
          color: appThemeColors.glassSurface,
          child: InkWell(
            onTap: onTap,
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: appThemeColors.cardBorder),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x0D000000),
                    blurRadius: 18,
                    offset: Offset(0, 5),
                  ),
                ],
              ),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final bool horizontal = constraints.maxWidth >= 600;

                  if (!horizontal) {
                    return Column(
                      children: [
                        ExploreCafeImage(item: item, height: 210),
                        ExploreCafeDetails(
                          item: item,
                          onDirectionTap: onDirectionTap,
                        ),
                      ],
                    );
                  }

                  return Row(
                    children: [
                      SizedBox(
                        width: 210,
                        child: ExploreCafeImage(item: item, height: 230),
                      ),
                      Expanded(
                        child: ExploreCafeDetails(
                          item: item,
                          onDirectionTap: onDirectionTap,
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class ExploreCafeImage extends StatelessWidget {
  final CafeItem item;
  final double height;

  const ExploreCafeImage({super.key, required this.item, required this.height});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return SizedBox(
      width: double.infinity,
      height: height,
      child: Stack(
        children: [
          Positioned.fill(child: ExploreNetworkImage(imageUrl: item.imageUrl)),
          Positioned(
            top: 12,
            left: 12,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
              decoration: BoxDecoration(
                color: colors.surface.withValues(alpha: 0.92),
                borderRadius: BorderRadius.circular(10),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x22000000),
                    blurRadius: 8,
                    offset: Offset(0, 3),
                  ),
                ],
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.near_me_outlined, color: colors.primary, size: 15),
                  const SizedBox(width: 5),
                  Text(
                    item.distance,
                    style: TextStyle(
                      color: colors.primary,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class ExploreCafeDetails extends StatelessWidget {
  final CafeItem item;
  final VoidCallback onDirectionTap;

  const ExploreCafeDetails({
    super.key,
    required this.item,
    required this.onDirectionTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  item.name,
                  style: TextStyle(
                    color: colors.onSurface,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Icon(Icons.star_rounded, color: colors.primary, size: 19),
              const SizedBox(width: 4),
              Text(
                item.rating,
                style: TextStyle(
                  color: colors.primary,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            item.description,
            style: TextStyle(
              color: colors.onSurfaceVariant,
              fontSize: 14,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: colors.secondaryContainer,
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: Text(
                    item.books,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: colors.primary,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              IconButton.filled(
                onPressed: onDirectionTap,
                style: IconButton.styleFrom(
                  backgroundColor: colors.primary,
                  foregroundColor: colors.onPrimary,
                ),
                icon: const Icon(Icons.directions_rounded),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
