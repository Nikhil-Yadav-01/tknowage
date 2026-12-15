import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/navigation/app_navigator.dart';
import '../../../core/utils/context_extensions.dart';
import '../../../shared/presentation/components/async_state_view.dart';
import '../../../shared/presentation/shells/full_page_shell.dart';
import '../../auth/presentation/providers/auth_session_provider.dart';
import 'providers/saved_addresses_controller.dart';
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
  bool _redirectedGuest = false;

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
          onSave: (structured) async {
            AppNavigator.pop(sheetContext);
            if (address != null) {
              final updated = await controller.updateAddress(
                id: address.id,
                title: structured.title,
                address: structured.address,
                addressLine1: structured.addressLine1,
                addressLine2: structured.addressLine2,
                city: structured.city,
                stateName: structured.state,
                postalCode: structured.postalCode,
                country: structured.country,
                latitude: structured.latitude,
                longitude: structured.longitude,
                isDefault: structured.isDefault,
              );
              if (!mounted) return;
              if (updated != null) {
                context.showSuccessSnackBar('Address updated');
              } else {
                context.showErrorSnackBar(
                  controller.lastErrorMessage ?? 'Failed to update address',
                );
              }
            } else {
              final added = await controller.addAddress(
                title: structured.title,
                address: structured.address,
                addressLine1: structured.addressLine1,
                addressLine2: structured.addressLine2,
                city: structured.city,
                stateName: structured.state,
                postalCode: structured.postalCode,
                country: structured.country,
                latitude: structured.latitude,
                longitude: structured.longitude,
                isDefault: structured.isDefault,
              );
              if (!mounted) return;
              if (added != null) {
                context.showSuccessSnackBar('Address added');
              } else {
                context.showErrorSnackBar(
                  controller.lastErrorMessage ?? 'Failed to add address',
                );
              }
            }
          },
        );
      },
    );
  }

  Future<void> _addFromMap() async {
    final result = await AppNavigator.toConfirmLocation(context);
    if (!mounted || result == null) return;

    final controller = ref.read(savedAddressesControllerProvider.notifier);
    final added = await controller.addFromMap(result);
    if (!mounted) return;

    if (added != null) {
      context.showSuccessSnackBar('Address saved successfully');
    } else {
      context.showErrorSnackBar(
        controller.lastErrorMessage ?? 'Failed to save address',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isGuest = ref.watch(
      authSessionProvider.select((session) => session.isGuestSession),
    );
    if (isGuest && !_redirectedGuest) {
      _redirectedGuest = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) AppNavigator.toLogin(context);
      });
    }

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
                  padding: const EdgeInsets.symmetric(vertical: 40),
                  child: Center(
                    child: Column(
                      children: [
                        Text(
                          data.addresses.isEmpty
                              ? 'No saved addresses yet'
                              : 'No saved addresses found',
                          style: TextStyle(color: colors.onSurfaceVariant),
                        ),
                        if (data.addresses.isEmpty) ...[
                          const SizedBox(height: 12),
                          OutlinedButton.icon(
                            onPressed: () => _openAddressForm(),
                            icon: const Icon(Icons.add_location_alt_outlined),
                            label: const Text('Add Address'),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ...filtered.map(
                (address) => Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: AddressCard(
                    address: address,
                    onEdit: () => _openAddressForm(address: address),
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
                onTap: _addFromMap,
              ),
            ],
          );
        },
      ),
    );
  }
}
