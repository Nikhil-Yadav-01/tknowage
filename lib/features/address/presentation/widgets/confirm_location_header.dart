import 'package:flutter/material.dart';
import '../../../../core/utils/context_extensions.dart';

class ConfirmLocationHeader extends StatelessWidget {
  final String address;

  const ConfirmLocationHeader({super.key, required this.address});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final primary = colors.primary;
    final textColor = colors.onSurface;
    final secondaryText = colors.onSurfaceVariant;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: primary.withAlpha(26),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(Icons.location_on, color: primary, size: 24),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Confirm Location',
                style: TextStyle(
                  color: textColor,
                  fontSize: 23,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                address,
                style: TextStyle(
                  color: secondaryText,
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
