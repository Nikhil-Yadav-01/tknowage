import 'package:flutter/material.dart';
import '../../../../core/utils/context_extensions.dart';
import '../../../../shared/presentation/components/t9a_map_view.dart';
import 'book_content_card.dart';
import 'book_details_models.dart';

class BookAvailabilityCard extends StatelessWidget {
  final List<AvailabilityItem> items;
  final double? fallbackLatitude;
  final double? fallbackLongitude;
  final String? fallbackLocationLabel;
  final bool isPhysicalAvailable;
  final bool isOnlineAvailable;
  final ValueChanged<AvailabilityItem> onDirectionsTap;
  final VoidCallback onMapTap;

  const BookAvailabilityCard({
    super.key,
    required this.items,
    this.fallbackLatitude,
    this.fallbackLongitude,
    this.fallbackLocationLabel,
    this.isPhysicalAvailable = true,
    this.isOnlineAvailable = true,
    required this.onDirectionsTap,
    required this.onMapTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return BookContentCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Availability & Location',
            style: TextStyle(
              color: colors.onSurface,
              fontSize: 22,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 16),
          if (items.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Text(
                isPhysicalAvailable
                    ? 'Available for doorstep delivery and peer shipping.'
                    : (isOnlineAvailable
                        ? 'Available digitally online.'
                        : 'Availability details not specified.'),
                style: TextStyle(
                  color: colors.outline,
                  fontSize: 14,
                  fontStyle: FontStyle.italic,
                ),
              ),
            )
          else
            ...List<Widget>.generate(items.length, (index) {
            final AvailabilityItem item = items[index];

            return Padding(
              padding: EdgeInsets.only(
                bottom: index == items.length - 1 ? 0 : 14,
              ),
              child: BookAvailabilityItemCard(
                item: item,
                onDirectionsTap: () => onDirectionsTap(item),
              ),
            );
          }),
          const SizedBox(height: 18),
          _buildMapPreview(items),
        ],
      ),
    );
  }

  Widget _buildMapPreview(List<AvailabilityItem> items) {
    final withCoords = items.where((i) => i.hasCoordinates).toList();
    final bool hasFallback =
        fallbackLatitude != null && fallbackLongitude != null;
    final double? previewLat =
        withCoords.isNotEmpty ? withCoords.first.latitude : fallbackLatitude;
    final double? previewLon =
        withCoords.isNotEmpty ? withCoords.first.longitude : fallbackLongitude;
    final List<T9AMapMarker> markers = withCoords.isNotEmpty
        ? withCoords
            .map(
              (i) => T9AMapMarker(
                latitude: i.latitude!,
                longitude: i.longitude!,
                icon: i.icon,
              ),
            )
            .toList()
        : (hasFallback
            ? [
                T9AMapMarker(
                  latitude: fallbackLatitude!,
                  longitude: fallbackLongitude!,
                ),
              ]
            : const []);

    final String label = withCoords.isNotEmpty
        ? '${withCoords.first.name} (${withCoords.first.distance})'
        : (hasFallback
            ? (fallbackLocationLabel ?? 'Listing Location on Map')
            : 'Location coordinates unavailable');

    return BookMapPreview(
      latitude: previewLat,
      longitude: previewLon,
      markers: markers,
      locationLabel: label,
      onTap: onMapTap,
    );
  }
}

class BookAvailabilityItemCard extends StatelessWidget {
  final AvailabilityItem item;
  final VoidCallback onDirectionsTap;

  const BookAvailabilityItemCard({
    super.key,
    required this.item,
    required this.onDirectionsTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final themeColors = context.appThemeColors;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colors.outlineVariant.withValues(alpha: 0.3)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Icon(item.icon, color: colors.primary),
              const SizedBox(width: 9),
              Expanded(
                child: Text(
                  item.name,
                  style: TextStyle(
                    color: colors.onSurface,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(
                  color: themeColors.badgeBackground,
                  borderRadius: BorderRadius.circular(30),
                ),
                child: const Text(
                  'In Stock',
                  style: TextStyle(
                    color: Color(0xFF15803D),
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Icon(
                Icons.location_on_outlined,
                color: colors.onSurfaceVariant,
                size: 15,
              ),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  item.distance,
                  style: TextStyle(
                    color: colors.onSurfaceVariant,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              IconButton(
                onPressed: onDirectionsTap,
                style: IconButton.styleFrom(
                  backgroundColor: colors.primaryContainer.withValues(
                    alpha: 0.12,
                  ),
                  foregroundColor: colors.primary,
                ),
                icon: const Icon(Icons.directions_outlined, size: 20),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class BookMapPreview extends StatelessWidget {
  final VoidCallback onTap;
  final String locationLabel;
  final double? latitude;
  final double? longitude;
  final List<T9AMapMarker> markers;

  const BookMapPreview({
    super.key,
    required this.onTap,
    this.locationLabel = 'Location coordinates unavailable',
    this.latitude,
    this.longitude,
    this.markers = const [],
  });

  bool get _hasCoordinates => latitude != null && longitude != null;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        width: double.infinity,
        height: 132,
        decoration: BoxDecoration(
          color: colors.surfaceContainerHigh,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: colors.outlineVariant.withValues(alpha: 0.45),
          ),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: !_hasCoordinates
              ? Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.location_off_outlined,
                      color: colors.outline,
                      size: 28,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      locationLabel,
                      style: TextStyle(
                        color: colors.onSurfaceVariant,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                )
              : Stack(
                  alignment: Alignment.center,
                  children: [
                    Positioned.fill(
                      child: IgnorePointer(
                        child: T9AMapView(
                          latitude: latitude!,
                          longitude: longitude!,
                          zoom: 13.8,
                          interactive: false,
                          markers: markers.isNotEmpty
                              ? markers
                              : [
                                  T9AMapMarker(
                                    latitude: latitude!,
                                    longitude: longitude!,
                                  ),
                                ],
                        ),
                      ),
                    ),
                    Positioned(
                      left: 12,
                      bottom: 10,
                      right: 12,
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: colors.surface.withValues(alpha: 0.92),
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: const [
                              BoxShadow(
                                color: Color(0x18000000),
                                blurRadius: 8,
                                offset: Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.map_outlined,
                                color: colors.primary,
                                size: 14,
                              ),
                              const SizedBox(width: 6),
                              Flexible(
                                child: Text(
                                  locationLabel,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: colors.onSurface,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}
