import 'package:flutter/material.dart';
import '../../../../core/utils/context_extensions.dart';
import '../../../../shared/presentation/components/app_choice_chip.dart';
import '../../../address/domain/models/saved_address.dart';

/// Interactive address selector for [BookCheckoutScreen] allowing users to quickly pick
/// from their saved addresses or add a new address.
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

  IconData _iconForType(AddressType type) {
    switch (type) {
      case AddressType.home:
        return Icons.home_outlined;
      case AddressType.work:
        return Icons.work_outline;
      case AddressType.other:
        return Icons.location_on_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    if (addresses.isEmpty) {
      return Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: colors.surfaceContainerLow,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: colors.outlineVariant.withAlpha(80)),
        ),
        child: Row(
          children: [
            Icon(Icons.location_off_outlined, color: colors.onSurfaceVariant, size: 20),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'No saved addresses yet',
                style: TextStyle(color: colors.onSurfaceVariant, fontSize: 13),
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
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Saved Addresses',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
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
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (final addr in addresses) ...[
                AppChoiceChip(
                  icon: Icon(
                    _iconForType(addr.type),
                    size: 16,
                    color: selectedAddress?.id == addr.id
                        ? colors.onPrimary
                        : colors.primary,
                  ),
                  label: addr.isDefault ? '${addr.title} (Default)' : addr.title,
                  selected: selectedAddress?.id == addr.id,
                  onSelected: (selected) {
                    if (selected) {
                      onAddressSelected(addr);
                    }
                  },
                ),
                const SizedBox(width: 8),
              ],
            ],
          ),
        ),
        const SizedBox(height: 12),
      ],
    );
  }
}
