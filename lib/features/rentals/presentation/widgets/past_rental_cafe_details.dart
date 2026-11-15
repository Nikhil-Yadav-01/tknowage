import 'package:flutter/material.dart';

import '../../../../core/utils/context_extensions.dart';
import 'rental_section_card.dart';

class PastRentalCafeDetails extends StatelessWidget {
  final String cafeName;
  final String cafeAddress;
  final String cafeCity;
  final VoidCallback onOpenMap;

  const PastRentalCafeDetails({
    super.key,
    required this.cafeName,
    required this.cafeAddress,
    required this.cafeCity,
    required this.onOpenMap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return RentalSectionCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'PARTNER CAF\u00C9',
                      style: TextStyle(
                        color: colors.outline,
                        fontSize: 11,
                        letterSpacing: 1.1,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 7),
                    Text(
                      cafeName,
                      style: TextStyle(
                        color: colors.onSurface,
                        fontSize: 21,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: colors.surfaceContainerHigh,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.local_cafe_rounded,
                  color: colors.primary,
                  size: 28,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.location_on_outlined, color: colors.outline, size: 21),
              const SizedBox(width: 9),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      cafeAddress,
                      style: TextStyle(
                        color: colors.onSurface,
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      cafeCity,
                      style: TextStyle(color: colors.outline, fontSize: 12),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          InkWell(
            onTap: onOpenMap,
            borderRadius: BorderRadius.circular(16),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: SizedBox(
                width: double.infinity,
                height: 132,
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: Image.network(
                        'https://lh3.googleusercontent.com/aida-public/AB6AXuDwY30YuCW4fv7gXdZnXbXYQDDJkvOzSdq0quRqA8R7GMc5fRq65ql3u_XyemVychR9DBPpLQVpJymHnNBGofdNs3x37kzHSOlG1JNWfxQp2a7_Mv5sFczdxDR96oDKmEdegx9zfg89MysqO7-9hYwxCR53mQqDWxLZ82LbxRd9AotNKvV2w2r8ORomqdX0HLNGVjHL7wX2rIBOkr983Y9rNqSzQPHecWHQRFVfcNw8dD-ydrVW9KO18Q',
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return ColoredBox(
                            color: colors.surfaceContainerHigh,
                            child: Center(
                              child: Icon(
                                Icons.map_outlined,
                                color: colors.primary,
                                size: 44,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    Positioned.fill(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.transparent,
                              Colors.black.withValues(alpha: 0.18),
                            ],
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      right: 12,
                      bottom: 12,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 11,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          color: colors.surface.withValues(alpha: 0.92),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.directions_outlined,
                              color: colors.primary,
                              size: 17,
                            ),
                            const SizedBox(width: 5),
                            Text(
                              'Directions',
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
              ),
            ),
          ),
        ],
      ),
    );
  }
}
