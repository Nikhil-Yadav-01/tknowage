import 'package:flutter/material.dart';

import '../../../../core/constants/app_options.dart';
import '../../../../core/utils/context_extensions.dart';
import '../../domain/models/listing_form_data.dart';

/// Shared card wrapping server-driven Listing Type (incl. Donation),
/// conditional Sale/Rent pricing, Condition chips, and Stock stepper.
class ListingPricingSection extends StatelessWidget {
  final List<ListingTypeOption> listingTypes;
  final int? selectedTypeId;
  final ValueChanged<int> onTypeSelected;
  final TextEditingController priceController;
  final TextEditingController rentController;
  final String selectedCondition;
  final ValueChanged<String> onConditionSelected;
  final int stockQuantity;
  final int minStock;
  final ValueChanged<int> onStockChanged;

  const ListingPricingSection({
    super.key,
    required this.listingTypes,
    required this.selectedTypeId,
    required this.onTypeSelected,
    required this.priceController,
    required this.rentController,
    required this.selectedCondition,
    required this.onConditionSelected,
    required this.stockQuantity,
    required this.onStockChanged,
    this.minStock = 1,
  });

  ListingTypeOption? get _selectedType {
    for (final t in listingTypes) {
      if (t.id == selectedTypeId) return t;
    }
    return null;
  }

  List<String> get _conditionOptions {
    if (AppOptions.bookConditions.contains(selectedCondition)) {
      return AppOptions.bookConditions;
    }
    return [selectedCondition, ...AppOptions.bookConditions];
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final activeType = _selectedType;
    final showSale = activeType?.allowsSale ?? false;
    final showRent = activeType?.allowsRent ?? false;
    final isDonation = activeType?.isDonation ?? false;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: colors.outlineVariant.withAlpha(70)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Pricing & Listing Type',
            style: TextStyle(
              color: colors.onSurface,
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: listingTypes.map((type) {
              final selected = type.id == selectedTypeId;
              return ChoiceChip(
                label: Text(type.displayLabel),
                selected: selected,
                onSelected: (_) => onTypeSelected(type.id),
                selectedColor: colors.primaryContainer,
                labelStyle: TextStyle(
                  color: selected
                      ? colors.onPrimaryContainer
                      : colors.onSurfaceVariant,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                ),
              );
            }).toList(),
          ),
          if (activeType != null && activeType.description.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              activeType.description,
              style: TextStyle(color: colors.outline, fontSize: 12),
            ),
          ],
          if (isDonation) ...[
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: colors.secondaryContainer.withValues(alpha: 0.35),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.volunteer_activism_outlined,
                    size: 18,
                    color: colors.onSecondaryContainer,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'This book will be listed as free. Readers only pay delivery.',
                      style: TextStyle(
                        color: colors.onSecondaryContainer,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
          if (showSale || showRent) ...[
            const SizedBox(height: 14),
            Row(
              children: [
                if (showSale)
                  Expanded(
                    child: TextFormField(
                      controller: priceController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: const InputDecoration(
                        labelText: 'Sale Price (₹) *',
                        prefixText: '₹ ',
                      ),
                      validator: (val) {
                        final parsed = double.tryParse(val?.trim() ?? '');
                        if (parsed == null || parsed <= 0) {
                          return 'Enter valid price';
                        }
                        return null;
                      },
                    ),
                  ),
                if (showSale && showRent) const SizedBox(width: 12),
                if (showRent)
                  Expanded(
                    child: TextFormField(
                      controller: rentController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: const InputDecoration(
                        labelText: 'Rent / Day (₹) *',
                        prefixText: '₹ ',
                      ),
                      validator: (val) {
                        final parsed = double.tryParse(val?.trim() ?? '');
                        if (parsed == null || parsed <= 0) {
                          return 'Enter valid rent';
                        }
                        return null;
                      },
                    ),
                  ),
              ],
            ),
          ],
          const SizedBox(height: 16),
          Text(
            'Condition',
            style: TextStyle(
              color: colors.onSurface,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _conditionOptions.map((c) {
              final selected = c == selectedCondition;
              return ChoiceChip(
                label: Text(c),
                selected: selected,
                onSelected: (_) => onConditionSelected(c),
                selectedColor: colors.primaryContainer,
                labelStyle: TextStyle(
                  color: selected
                      ? colors.onPrimaryContainer
                      : colors.onSurfaceVariant,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Text(
                'Stock Quantity',
                style: TextStyle(
                  color: colors.onSurface,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Spacer(),
              IconButton(
                onPressed: stockQuantity > minStock
                    ? () => onStockChanged(stockQuantity - 1)
                    : null,
                icon: const Icon(Icons.remove_circle_outline_rounded),
              ),
              Text(
                '$stockQuantity',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
              IconButton(
                onPressed: stockQuantity < 999
                    ? () => onStockChanged(stockQuantity + 1)
                    : null,
                icon: const Icon(Icons.add_circle_outline_rounded),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Shared card for online/physical availability toggles and pickup coordinates.
class ListingAvailabilitySection extends StatelessWidget {
  final bool isOnlineAvailable;
  final bool isPhysicalAvailable;
  final String locationLabel;
  final bool hasCoordinates;
  final ValueChanged<bool> onOnlineChanged;
  final ValueChanged<bool> onPhysicalChanged;
  final VoidCallback onPickLocation;

  const ListingAvailabilitySection({
    super.key,
    required this.isOnlineAvailable,
    required this.isPhysicalAvailable,
    required this.locationLabel,
    required this.hasCoordinates,
    required this.onOnlineChanged,
    required this.onPhysicalChanged,
    required this.onPickLocation,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Material(
      color: colors.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: colors.outlineVariant.withAlpha(70)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Availability & Pickup Location',
              style: TextStyle(
                color: colors.onSurface,
                fontSize: 15,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 6),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Available Online'),
              subtitle: const Text(
                'Readers can order this listing through the app.',
              ),
              value: isOnlineAvailable,
              onChanged: onOnlineChanged,
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Physical Pickup'),
              subtitle: const Text('Allow local pickup or courier handover.'),
              value: isPhysicalAvailable,
              onChanged: onPhysicalChanged,
            ),
            const Divider(height: 16),
            InkWell(
              onTap: onPickLocation,
              borderRadius: BorderRadius.circular(12),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Row(
                  children: [
                    Icon(
                      Icons.location_on_outlined,
                      color: hasCoordinates ? colors.primary : colors.outline,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            hasCoordinates
                                ? 'Pickup Location'
                                : 'Select Pickup Location',
                            style: TextStyle(
                              color: colors.onSurface,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            locationLabel,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style:
                                TextStyle(color: colors.outline, fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                    Icon(Icons.chevron_right_rounded, color: colors.outline),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
