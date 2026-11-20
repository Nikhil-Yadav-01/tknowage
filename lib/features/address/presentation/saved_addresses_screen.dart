import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/navigation/app_navigator.dart';
import '../../../core/utils/context_extensions.dart';
import '../../../shared/presentation/components/async_state_view.dart';
import '../../../shared/presentation/shells/full_page_shell.dart';
import 'providers/saved_addresses_controller.dart';
import 'widgets/address_bottom_nav.dart';
import 'widgets/address_card.dart';
import 'widgets/address_form_sheet.dart';
import 'widgets/address_search_bar.dart';
import 'widgets/nearby_map_view.dart';
import 'widgets/saved_addresses_loading_skeleton.dart';

class SavedAddressesScreen extends ConsumerStatefulWidget {
  const SavedAddressesScreen({super.key});

  @override
  ConsumerState<SavedAddressesScreen> createState() =>
      _SavedAddressesScreenState();
}

class _SavedAddressesScreenState extends ConsumerState<SavedAddressesScreen> {
  final TextEditingController _searchController = TextEditingController();
  int _selectedTab = 3;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _openAddressForm({SavedAddress? address}) async {
    final controller = ref.read(savedAddressesControllerProvider.notifier);

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return AddressFormSheet(
          address: address,
          onSave: (title, fullAddress) async {
            AppNavigator.pop(sheetContext);
            if (address != null) {
              final updated = await controller.updateAddress(
                id: address.id,
                title: title,
                address: fullAddress,
              );
              if (!mounted) return;
              if (updated != null) {
                context.showSuccessSnackBar('Address updated');
              } else {
                context.showErrorSnackBar('Failed to update address');
              }
            } else {
              final added = await controller.addAddress(
                title: title,
                address: fullAddress,
              );
              if (!mounted) return;
              if (added != null) {
                context.showSuccessSnackBar('Address added');
              } else {
                context.showErrorSnackBar('Failed to add address');
              }
            }
          },
        );
      },
    );
  }

  Future<void> _deleteAddress(SavedAddress address) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Delete Address'),
          content: Text('Are you sure you want to delete "${address.title}"?'),
          actions: [
            TextButton(
              onPressed: () => AppNavigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => AppNavigator.pop(dialogContext, true),
              child: Text(
                'Delete',
                style: TextStyle(color: context.colors.error),
              ),
            ),
          ],
        );
      },
    );

    if (!mounted || shouldDelete != true) return;

    final success = await ref
        .read(savedAddressesControllerProvider.notifier)
        .deleteAddress(address.id);
    if (!mounted) return;

    if (success) {
      context.showSuccessSnackBar('Address deleted');
    } else {
      context.showErrorSnackBar('Failed to delete address');
    }
  }

  Future<void> _addFromMap() async {
    final result = await AppNavigator.toConfirmLocation(context);
    if (!mounted || result == null) return;

    final added = await ref
        .read(savedAddressesControllerProvider.notifier)
        .addFromMap(result);
    if (!mounted) return;

    if (added != null) {
      context.showSuccessSnackBar('Address saved successfully');
    } else {
      context.showErrorSnackBar('Failed to save address');
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final state = ref.watch(savedAddressesControllerProvider);
    final controller = ref.read(savedAddressesControllerProvider.notifier);

    return FullPageShell(
      backgroundColor: context.theme.scaffoldBackgroundColor,
      title: 'Saved Addresses',
      actions: [
        IconButton(
          tooltip: 'Add address',
          icon: Icon(Icons.add_location_alt_outlined, color: colors.primary),
          onPressed: _addFromMap,
        ),
        const SizedBox(width: 8),
      ],
      maxWidth: 700,
      padding: const EdgeInsets.fromLTRB(20, 28, 20, 32),
      bottomNavigationBar: AddressBottomNav(
        selectedTab: _selectedTab,
        onTabSelected: (index) {
          setState(() {
            _selectedTab = index;
          });
          if (index != 3) {
            final tabName =
                ['Library', 'Rentals', 'Saved', 'Account'][index];
            context.showInfoSnackBar('$tabName navigation not connected');
          }
        },
      ),
      body: AsyncStateView<SavedAddressesFeedData>(
        value: state,
        loading: const SavedAddressesLoadingSkeleton(),
        onRetry: () => controller.refresh(),
        builder: (data) {
          final filtered = data.filteredAddresses;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AddressSearchBar(
                controller: _searchController,
                onChanged: (value) => controller.setSearchQuery(value),
              ),
              const SizedBox(height: 28),
              if (filtered.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 50),
                  child: Center(
                    child: Text(
                      'No saved addresses found',
                      style: TextStyle(color: colors.onSurfaceVariant),
                    ),
                  ),
                ),
              ...filtered.map(
                (address) => Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: AddressCard(
                    address: address,
                    onEdit: () => _openAddressForm(address: address),
                    onDelete: () => _deleteAddress(address),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'NEARBY VIEW',
                style: TextStyle(
                  color: colors.outline,
                  fontSize: 13,
                  letterSpacing: 1,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 12),
              NearbyMapView(
                mapImage: data.mapImageUrl,
                onTap: _addFromMap,
              ),
            ],
          );
        },
      ),
    );
  }
}
