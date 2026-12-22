import 'package:flutter/material.dart';

import '../../../../core/utils/context_extensions.dart';
import '../../../address/domain/models/saved_address.dart';

/// Vertical selectable radio address cards for [BookCheckoutScreen].
/// Allows selecting an existing saved address or adding a new one (no edit).
class CheckoutAddressSelector extends StatelessWidget {
  final List<SavedAddress> addresses;
  final SavedAddress? selectedAddress;
  final ValueChanged<SavedAddress> onAddressSelected;
  final VoidCallback onAddNewAddress;

  const CheckoutAddressSelector({
    super.key,
    required this.addresses,
    required this.selectedAddress,
    required this.onAddressSelected,
    required this.onAddNewAddress,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    if (addresses.isEmpty) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
        decoration: BoxDecoration(
          color: colors.surfaceContainerLow,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: colors.outlineVariant.withAlpha(80)),
        ),
        child: Row(
          children: [
            Icon(
              Icons.location_off_outlined,
              color: colors.onSurfaceVariant,
              size: 22,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'No saved addresses yet',
                style: TextStyle(
                  color: colors.onSurfaceVariant,
                  fontSize: 13.5,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            TextButton.icon(
              onPressed: onAddNewAddress,
              icon: const Icon(Icons.add, size: 16),
              label: const Text('Add Address'),
              style: TextButton.styleFrom(
                visualDensity: VisualDensity.compact,
                padding: const EdgeInsets.symmetric(horizontal: 8),
              ),
            ),
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Select Delivery Address',
              style: TextStyle(
                fontSize: 14.5,
                fontWeight: FontWeight.w700,
                color: colors.onSurface,
              ),
            ),
            TextButton.icon(
              onPressed: onAddNewAddress,
              icon: const Icon(Icons.add, size: 16),
              label: const Text('Add New'),
              style: TextButton.styleFrom(
                visualDensity: VisualDensity.compact,
                foregroundColor: colors.primary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        for (int i = 0; i < addresses.length; i++) ...[
          _AddressOptionCard(
            address: addresses[i],
            selected: selectedAddress?.id == addresses[i].id,
            onTap: () => onAddressSelected(addresses[i]),
          ),
          if (i < addresses.length - 1) const SizedBox(height: 10),
        ],
      ],
    );
  }
}

class _AddressOptionCard extends StatelessWidget {
  final SavedAddress address;
  final bool selected;
  final VoidCallback onTap;

  const _AddressOptionCard({
    required this.address,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final heading = address.primaryLine;
    final details = address.formattedDetails;
    final showDetails = details.isNotEmpty && details != heading;

    return Material(
      color: selected
          ? colors.primary.withValues(alpha: 0.08)
          : colors.surface,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: selected
                  ? colors.primary
                  : colors.outlineVariant.withAlpha(80),
              width: selected ? 1.6 : 1,
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 1),
                child: Icon(
                  selected
                      ? Icons.radio_button_checked
                      : Icons.radio_button_off,
                  color: selected ? colors.primary : colors.onSurfaceVariant,
                  size: 21,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            heading,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 14.5,
                              fontWeight: FontWeight.w700,
                              color: colors.onSurface,
                            ),
                          ),
                        ),
                        if (address.isDefault) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: colors.primary.withAlpha(26),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              'Default',
                              style: TextStyle(
                                color: colors.primary,
                                fontSize: 10.5,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    if (showDetails) ...[
                      const SizedBox(height: 4),
                      Text(
                        details,
                        style: TextStyle(
                          fontSize: 12.5,
                          color: colors.onSurfaceVariant,
                          height: 1.35,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
