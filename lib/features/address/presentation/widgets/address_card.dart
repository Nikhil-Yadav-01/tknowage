import 'package:flutter/material.dart';
import '../../../../core/utils/context_extensions.dart';
import '../../domain/models/saved_address.dart';

class AddressCard extends StatelessWidget {
  final SavedAddress address;
  final VoidCallback onEdit;
  final VoidCallback? onDelete;

  const AddressCard({
    super.key,
    required this.address,
    required this.onEdit,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final primary = colors.primary;
    final textColor = colors.onSurface;
    final secondaryText = colors.onSurfaceVariant;
    final error = colors.error;
    final themeColors = context.appThemeColors;
    final isDark = context.theme.brightness == Brightness.dark;
    final heading = address.primaryLine;
    final details = address.formattedDetails;
    final showDetails = details.isNotEmpty && details != heading;
    final hasDistance = address.distance.trim().isNotEmpty &&
        address.distance != 'Distance unavailable';

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: themeColors.softBorder),
        boxShadow: [
          BoxShadow(
            color: isDark ? Colors.black26 : const Color(0x0D000000),
            blurRadius: 20,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                height: 48,
                width: 48,
                decoration: BoxDecoration(
                  color: primary.withAlpha(26),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(Icons.location_on_rounded, color: primary, size: 24),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            heading,
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                              color: textColor,
                            ),
                          ),
                        ),
                        if (address.isDefault) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: primary.withAlpha(26),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              'Default',
                              style: TextStyle(
                                color: primary,
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    if (showDetails) ...[
                      const SizedBox(height: 6),
                      Text(
                        details,
                        style: TextStyle(
                          fontSize: 14,
                          color: secondaryText,
                          height: 1.5,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Divider(color: colors.outlineVariant.withAlpha(60), height: 1),
          const SizedBox(height: 12),
          Row(
            children: [
              if (hasDistance)
                Flexible(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: colors.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(30),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.near_me, size: 15, color: primary),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            address.distance,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: primary,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              const Spacer(),
              IconButton(
                tooltip: 'Edit address',
                icon: Icon(Icons.edit_outlined, color: primary),
                onPressed: onEdit,
              ),
              if (onDelete != null)
                IconButton(
                  tooltip: 'Delete address',
                  icon: Icon(Icons.delete_outline, color: error),
                  onPressed: onDelete,
                ),
            ],
          ),
        ],
      ),
    );
  }
}
