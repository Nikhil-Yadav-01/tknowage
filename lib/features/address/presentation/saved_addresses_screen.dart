import 'package:flutter/material.dart';
import '../../../core/constants/app_network_images.dart';
import '../../../core/utils/context_extensions.dart';
import '../../../shared/presentation/shells/full_page_shell.dart';
import '../domain/saved_address.dart';
import 'confirm_location_screen.dart';
import 'widgets/address_bottom_nav.dart';
import 'widgets/address_card.dart';
import 'widgets/address_form_sheet.dart';
import 'widgets/address_search_bar.dart';
import 'widgets/nearby_map_view.dart';

class SavedAddressesScreen extends StatefulWidget {
  const SavedAddressesScreen({super.key});

  @override
  State<SavedAddressesScreen> createState() => _SavedAddressesScreenState();
}

class _SavedAddressesScreenState extends State<SavedAddressesScreen> {
  static const String mapImage = AppNetworkImages.mapSavedAddress;

  final TextEditingController _searchController = TextEditingController();

  final List<SavedAddress> _addresses = [
    SavedAddress(
      title: 'Home',
      address: '242 Blue Horizon Avenue, Apt 4B, Cloud District, Metropolis',
      distance: '0.8 km away',
      icon: Icons.home_rounded,
    ),
    SavedAddress(
      title: 'Work',
      address: 'Tech Plaza, Building 7, Floor 12, Innovation Way, SV',
      distance: '12.4 km away',
      icon: Icons.work_rounded,
    ),
    SavedAddress(
      title: "Luna's Cafe",
      address: '108 Espresso Street, Corner of Latte Blvd, Riverside',
      distance: '3.2 km away',
      icon: Icons.favorite_rounded,
    ),
  ];

  String _query = '';
  int _selectedTab = 3;

  List<SavedAddress> get _filteredAddresses {
    final query = _query.toLowerCase();

    return _addresses.where((item) {
      return item.title.toLowerCase().contains(query) ||
          item.address.toLowerCase().contains(query);
    }).toList();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
      );
  }

  Future<void> _openAddressForm({SavedAddress? address}) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return AddressFormSheet(
          address: address,
          onSave: (title, fullAddress) {
            setState(() {
              if (address != null) {
                address.title = title;
                address.address = fullAddress;
              } else {
                _addresses.add(
                  SavedAddress(
                    title: title,
                    address: fullAddress,
                    distance: 'Distance unavailable',
                    icon: Icons.location_on_rounded,
                  ),
                );
              }
            });
            Navigator.pop(sheetContext);
            _showMessage(address != null ? 'Address updated' : 'Address added');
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
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, true),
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

    setState(() {
      _addresses.remove(address);
    });

    _showMessage('Address deleted');
  }

  void _addFromMap(Map<String, String> result) {
    setState(() {
      _addresses.add(
        SavedAddress(
          title: result['label'] ?? 'Other',
          address:
              [
                    result['flat'],
                    result['floor'],
                    result['address'],
                    result['landmark'],
                  ]
                  .whereType<String>()
                  .where((value) => value.trim().isNotEmpty)
                  .join(', '),
          distance: 'Distance unavailable',
          icon: result['label'] == 'Home'
              ? Icons.home_rounded
              : result['label'] == 'Work'
              ? Icons.work_rounded
              : Icons.location_on_rounded,
        ),
      );
    });

    _showMessage('Address saved successfully');
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return FullPageShell(
      backgroundColor: context.theme.scaffoldBackgroundColor,
      title: 'Saved Addresses',
      actions: [
        IconButton(
          tooltip: 'Add address',
          icon: Icon(Icons.add_location_alt_outlined, color: colors.primary),
          onPressed: () async {
            final result = await Navigator.push<Map<String, String>>(
              context,
              MaterialPageRoute(builder: (_) => const ConfirmLocationScreen()),
            );

            if (!mounted || result == null) return;
            _addFromMap(result);
          },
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
            _showMessage(
              '${['Library', 'Rentals', 'Saved', 'Account'][index]} navigation not connected',
            );
          }
        },
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AddressSearchBar(
            controller: _searchController,
            onChanged: (value) {
              setState(() {
                _query = value.trim();
              });
            },
          ),
          const SizedBox(height: 28),
          if (_filteredAddresses.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 50),
              child: Center(
                child: Text(
                  'No saved addresses found',
                  style: TextStyle(color: colors.onSurfaceVariant),
                ),
              ),
            ),
          ..._filteredAddresses.map(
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
            mapImage: mapImage,
            onTap: () async {
              final result = await Navigator.push<Map<String, String>>(
                context,
                MaterialPageRoute(
                  builder: (_) => const ConfirmLocationScreen(),
                ),
              );

              if (!mounted || result == null) return;
              _addFromMap(result);
            },
          ),
        ],
      ),
    );
  }
}
