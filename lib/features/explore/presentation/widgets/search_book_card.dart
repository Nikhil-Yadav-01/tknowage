import 'package:flutter/material.dart';

import '../../../../core/network/api_endpoints.dart';
import '../../../../core/utils/app_formatters.dart';
import '../../../../core/utils/context_extensions.dart';
import 'search_models.dart';

class SearchBookCard extends StatelessWidget {
  final SearchBookItem book;
  final VoidCallback onTap;
  final VoidCallback onFavoriteTap;

  const SearchBookCard({
    super.key,
    required this.book,
    required this.onTap,
    required this.onFavoriteTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Opacity(
      opacity: book.isAvailable ? 1 : 0.78,
      child: Material(
        color: colors.surface,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: colors.outlineVariant.withValues(alpha: 0.3),
              ),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x0D000000),
                  blurRadius: 18,
                  offset: Offset(0, 5),
                ),
              ],
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildBookImage(context),
                const SizedBox(width: 14),
                Expanded(
                  child: SizedBox(
                    height: 142,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildTitleSection(context),
                        const Spacer(),
                        _buildPricingSection(context),
                        const SizedBox(height: 7),
                        _buildLocationChip(context),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBookImage(BuildContext context) {
    final colors = context.colors;
    final resolvedUrl = ApiEndpoints.resolveMediaUrl(book.imageUrl);

    return Stack(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(11),
          child: SizedBox(
            width: 96,
            height: 142,
            child: resolvedUrl.isEmpty
                ? ColoredBox(
                    color: colors.surfaceContainer,
                    child: Center(
                      child: Icon(
                        Icons.menu_book_rounded,
                        color: colors.primary,
                        size: 36,
                      ),
                    ),
                  )
                : Image.network(
                    resolvedUrl,
                    fit: BoxFit.cover,
                    loadingBuilder: (context, child, loadingProgress) {
                      if (loadingProgress == null) return child;

                      return ColoredBox(
                        color: colors.surfaceContainer,
                        child: Center(
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: colors.primary,
                          ),
                        ),
                      );
                    },
                    errorBuilder: (context, error, stackTrace) {
                      return ColoredBox(
                        color: colors.surfaceContainer,
                        child: Center(
                          child: Icon(
                            Icons.menu_book_rounded,
                            color: colors.primary,
                            size: 36,
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ),
        if (!book.isAvailable)
          Positioned.fill(
            child: Container(
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.42),
                borderRadius: BorderRadius.circular(11),
              ),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: colors.error,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Text(
                  'RENTED OUT',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 9,
                    letterSpacing: 0.6,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildTitleSection(BuildContext context) {
    final colors = context.colors;

    return Stack(
      children: [
        Padding(
          padding: const EdgeInsets.only(right: 34),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                book.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: colors.onSurface,
                  fontSize: 15,
                  height: 1.25,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                book.author,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: colors.onSurfaceVariant,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  if (book.rating > 0) ...[
                    Icon(Icons.star_rounded, color: colors.primary, size: 17),
                    const SizedBox(width: 3),
                    Text(
                      book.rating.toStringAsFixed(1),
                      style: TextStyle(
                        color: colors.onSurface,
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (book.reviewCount.isNotEmpty) ...[
                      const SizedBox(width: 4),
                      Text(
                        '(${book.reviewCount})',
                        style: TextStyle(color: colors.outline, fontSize: 11),
                      ),
                    ],
                  ],
                  if (book.condition != null && book.condition!.isNotEmpty) ...[
                    if (book.rating > 0) const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 7,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: colors.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        book.condition!,
                        style: TextStyle(
                          color: colors.onSurfaceVariant,
                          fontSize: 10,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                  if (book.listingTypeName != null &&
                      book.listingTypeName!.isNotEmpty &&
                      book.rating <= 0) ...[
                    if (book.condition != null && book.condition!.isNotEmpty)
                      const SizedBox(width: 6),
                    Text(
                      book.listingTypeName!,
                      style: TextStyle(
                        color: colors.primary,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
        Positioned(
          top: -8,
          right: -8,
          child: IconButton(
            onPressed: onFavoriteTap,
            icon: Icon(
              book.isFavorite
                  ? Icons.favorite_rounded
                  : Icons.favorite_border_rounded,
              color: book.isFavorite ? colors.error : colors.primary,
              size: 22,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPricingSection(BuildContext context) {
    final colors = context.colors;
    final bool showRent = book.isRentable;
    final bool showBuy = book.isPurchasable;

    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 7,
      runSpacing: 3,
      children: [
        if (showRent)
          Text(
            'Rent at ${AppFormatters.rupee(book.rentPrice)}/day',
            style: TextStyle(
              color: book.isAvailable ? colors.primary : colors.outline,
              fontSize: 12,
              decoration: book.isAvailable
                  ? TextDecoration.none
                  : TextDecoration.lineThrough,
              fontWeight: FontWeight.w700,
            ),
          ),
        if (showRent && showBuy)
          Text('\u2022', style: TextStyle(color: colors.outline, fontSize: 11)),
        if (showBuy)
          Text(
            'Buy at ${AppFormatters.rupee(book.buyPrice)}',
            style: TextStyle(
              color: colors.onSurface,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
      ],
    );
  }

  Widget _buildLocationChip(BuildContext context) {
    final colors = context.colors;
    final hasName = book.locationName.trim().isNotEmpty;
    if (!hasName && !book.hasKnownDistance) {
      return const SizedBox.shrink();
    }

    final String label;
    if (hasName && book.hasKnownDistance) {
      label = '${book.locationName} (${book.distanceKm.toStringAsFixed(1)} km)';
    } else if (hasName) {
      label = book.locationName;
    } else {
      label = '${book.distanceKm.toStringAsFixed(1)} km away';
    }

    return Container(
      constraints: const BoxConstraints(maxWidth: 230),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: book.isAvailable
            ? colors.secondaryContainer
            : colors.surfaceContainer,
        borderRadius: BorderRadius.circular(30),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.location_on_outlined,
            size: 14,
            color: book.isAvailable ? colors.primary : colors.outline,
          ),
          const SizedBox(width: 3),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: book.isAvailable ? colors.primary : colors.outline,
                fontSize: 10,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
