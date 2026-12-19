import 'package:flutter/material.dart';
import '../../../../core/utils/context_extensions.dart';

class CafeDetailsView extends StatelessWidget {
  final bool isVisible;
  final String cafeAddress;
  final String cafeTiming;
  final String? distanceText;

  const CafeDetailsView({
    required this.isVisible,
    this.cafeAddress = '',
    this.cafeTiming = '',
    this.distanceText,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final cleanAddress = cafeAddress.trim();
    final cleanTiming = cafeTiming.trim();
    final cleanDistance = distanceText?.trim() ?? '';

    if (cleanAddress.isEmpty && cleanTiming.isEmpty && cleanDistance.isEmpty) {
      return const SizedBox.shrink();
    }

    return AnimatedCrossFade(
      duration: const Duration(milliseconds: 220),
      crossFadeState:
          isVisible ? CrossFadeState.showFirst : CrossFadeState.showSecond,
      firstChild: Padding(
        padding: const EdgeInsets.only(top: 14),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: colors.surfaceContainer.withValues(alpha: 0.45),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: colors.outlineVariant.withValues(alpha: 0.4),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (cleanAddress.isNotEmpty)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.location_on_outlined,
                      size: 16,
                      color: colors.primary,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        cleanAddress,
                        style: TextStyle(
                          color: colors.onSurface,
                          fontSize: 12,
                          height: 1.35,
                        ),
                      ),
                    ),
                  ],
                ),
              if (cleanTiming.isNotEmpty || cleanDistance.isNotEmpty) ...[
                if (cleanAddress.isNotEmpty) const SizedBox(height: 6),
                Row(
                  children: [
                    Icon(
                      Icons.access_time_rounded,
                      size: 15,
                      color: colors.outline,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        [
                          if (cleanTiming.isNotEmpty) cleanTiming,
                          if (cleanDistance.isNotEmpty) cleanDistance,
                        ].join(' • '),
                        style: TextStyle(
                          color: colors.outline,
                          fontSize: 11,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
      secondChild: const SizedBox.shrink(),
    );
  }
}
