import 'package:flutter/material.dart';
import '../../../../core/utils/context_extensions.dart';
import 'book_content_card.dart';
import 'book_details_models.dart';

class BookAvailabilityCard extends StatelessWidget {
  final List<AvailabilityItem> items;
  final ValueChanged<AvailabilityItem> onDirectionsTap;
  final VoidCallback onMapTap;

  const BookAvailabilityCard({
    super.key,
    required this.items,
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
            'Available Nearby',
            style: TextStyle(
              color: colors.onSurface,
              fontSize: 23,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 22),
          if (items.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Text(
                'Available for doorstep delivery and peer shipping.',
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
          const SizedBox(height: 22),
          BookMapPreview(onTap: onMapTap),
        ],
      ),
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

  const BookMapPreview({super.key, required this.onTap});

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
        child: Stack(
          alignment: Alignment.center,
          children: [
            Positioned.fill(
              child: CustomPaint(
                painter: MapPatternPainter(
                  lineColor: colors.outlineVariant.withValues(alpha: 0.45),
                ),
              ),
            ),
            Container(
              width: 54,
              height: 54,
              decoration: BoxDecoration(
                color: colors.surface.withValues(alpha: 0.82),
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.map_outlined, color: colors.outline, size: 34),
            ),
            Positioned(
              left: 14,
              bottom: 12,
              child: Text(
                'Indiranagar, Bangalore',
                style: TextStyle(
                  color: colors.onSurfaceVariant,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class MapPatternPainter extends CustomPainter {
  final Color lineColor;

  MapPatternPainter({required this.lineColor});

  @override
  void paint(Canvas canvas, Size size) {
    final Paint linePaint = Paint()
      ..color = lineColor
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    final Path pathOne = Path()
      ..moveTo(0, size.height * 0.25)
      ..quadraticBezierTo(
        size.width * 0.35,
        size.height * 0.05,
        size.width,
        size.height * 0.35,
      );

    final Path pathTwo = Path()
      ..moveTo(size.width * 0.1, size.height)
      ..quadraticBezierTo(
        size.width * 0.5,
        size.height * 0.45,
        size.width * 0.8,
        0,
      );

    final Path pathThree = Path()
      ..moveTo(0, size.height * 0.72)
      ..lineTo(size.width, size.height * 0.62);

    canvas
      ..drawPath(pathOne, linePaint)
      ..drawPath(pathTwo, linePaint)
      ..drawPath(pathThree, linePaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return false;
  }
}
