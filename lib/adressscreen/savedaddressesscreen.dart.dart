
import 'package:flutter/material.dart';
import 'confirm_location_screen.dart';

class SavedAddressesScreen extends StatefulWidget {
  const SavedAddressesScreen({super.key});

  @override
  State<SavedAddressesScreen> createState() =>
      _SavedAddressesScreenState();
}

class _SavedAddressesScreenState extends State<SavedAddressesScreen> {
  static const Color primary = Color(0xFF00658E);
  static const Color primaryLight = Color(0xFF35B6F6);
  static const Color background = Color(0xFFF6FAFF);
  static const Color textColor = Color(0xFF171C20);
  static const Color secondaryText = Color(0xFF3E4850);
  static const Color outline = Color(0xFFBDC8D1);
  static const Color error = Color(0xFFBA1A1A);

  static const String mapImage =
      'https://lh3.googleusercontent.com/aida-public/'
      'AB6AXuD0iOIP0_BkkSf0pnlNgCxFnNj2OLqH5kMkGJlIuIE-0tzP5-fYL-6h6lrNfOOMapwJ40AOgb3019NbAWtOgyaMLOEpoqW0y_zdXjrhkpqe0gz3gb6C4F3dXXdCOPILY53HDsP9s-51z6R_bCjUz-S4p1Fp5S1VzvIRhU6t69pMkRvK3AP-P09W0h7DVLAB-l8A4jugcC3EqwtZZFVmVfFv-c8sY3jNDNnVWNUDpFlyrMrMWiY31KWStA';

  final TextEditingController _searchController =
  TextEditingController();

  final List<SavedAddress> _addresses = [
    SavedAddress(
      title: 'Home',
      address:
      '242 Blue Horizon Avenue, Apt 4B, Cloud District, Metropolis',
      distance: '0.8 km away',
      icon: Icons.home_rounded,
    ),
    SavedAddress(
      title: 'Work',
      address:
      'Tech Plaza, Building 7, Floor 12, Innovation Way, SV',
      distance: '12.4 km away',
      icon: Icons.work_rounded,
    ),
    SavedAddress(
      title: "Luna's Cafe",
      address:
      '108 Espresso Street, Corner of Latte Blvd, Riverside',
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
        SnackBar(
          content: Text(message),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  Future<void> _openAddressForm({SavedAddress? address}) async {
    final isEditing = address != null;

    final titleController = TextEditingController(
      text: address?.title ?? '',
    );
    final addressController = TextEditingController(
      text: address?.address ?? '',
    );

    final formKey = GlobalKey<FormState>();

    try {
      await showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (sheetContext) {
          return Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(sheetContext).viewInsets.bottom,
            ),
            child: Container(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(
                  top: Radius.circular(24),
                ),
              ),
              child: SafeArea(
                top: false,
                child: SingleChildScrollView(
                  child: Form(
                    key: formKey,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Center(
                          child: Container(
                            width: 44,
                            height: 5,
                            decoration: BoxDecoration(
                              color: outline,
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        ),
                        const SizedBox(height: 22),
                        Text(
                          isEditing ? 'Edit Address' : 'Add New Address',
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: textColor,
                          ),
                        ),
                        const SizedBox(height: 22),
                        TextFormField(
                          controller: titleController,
                          decoration: _inputDecoration(
                            'Address Label',
                            Icons.label_outline,
                          ),
                          validator: (value) =>
                          value == null || value.trim().isEmpty
                              ? 'Enter address label'
                              : null,
                        ),
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: addressController,
                          maxLines: 3,
                          decoration: _inputDecoration(
                            'Full Address',
                            Icons.location_on_outlined,
                          ),
                          validator: (value) =>
                          value == null || value.trim().isEmpty
                              ? 'Enter full address'
                              : null,
                        ),
                        const SizedBox(height: 24),
                        SizedBox(
                          width: double.infinity,
                          height: 52,
                          child: ElevatedButton(
                            onPressed: () {
                              if (!formKey.currentState!.validate()) {
                                return;
                              }

                              final title = titleController.text.trim();
                              final fullAddress =
                              addressController.text.trim();

                              setState(() {
                                if (isEditing) {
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

                              _showMessage(
                                isEditing
                                    ? 'Address updated'
                                    : 'Address added',
                              );
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: primary,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: Text(
                              isEditing ? 'Save Changes' : 'Add Address',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      );
    } finally {
      titleController.dispose();
      addressController.dispose();
    }
  }

  InputDecoration _inputDecoration(
      String label,
      IconData icon,
      ) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, color: primary),
      filled: true,
      fillColor: const Color(0xFFF0F4F9),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
    );
  }

  Future<void> _deleteAddress(SavedAddress address) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Delete Address'),
          content: Text(
            'Are you sure you want to delete "${address.title}"?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text(
                'Delete',
                style: TextStyle(color: error),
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        toolbarHeight: 64,
        backgroundColor: background,
        surfaceTintColor: Colors.transparent,
        elevation: 1,
        shadowColor: Colors.black12,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back,
            color: primary,
          ),
          onPressed: () => Navigator.maybePop(context),
        ),
        title: const Text(
          'Saved Addresses',
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
            color: primary,
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Add address',
            icon: const Icon(
              Icons.add_location_alt_outlined,
              color: primary,
            ),

            onPressed: () async {
              final result = await Navigator.push<Map<String, String>>(
                context,
                MaterialPageRoute(
                  builder: (_) => const ConfirmLocationScreen(),
                ),
              );

              if (!mounted || result == null) return;

              setState(() {
                _addresses.add(
                  SavedAddress(
                    title: result['label'] ?? 'Other',
                    address: [
                      result['flat'],
                      result['floor'],
                      result['address'],
                      result['landmark'],
                    ].whereType<String>()
                        .where((value) => value.isNotEmpty)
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
            },

          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 700),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 28, 20, 32),
            children: [
              TextField(
                controller: _searchController,
                onChanged: (value) {
                  setState(() {
                    _query = value.trim();
                  });
                },
                decoration: InputDecoration(
                  hintText: 'Search saved places...',
                  prefixIcon: const Icon(
                    Icons.search,
                    color: Color(0xFF6E7881),
                  ),
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding:
                  const EdgeInsets.symmetric(vertical: 17),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(
                      color: Color(0xFFD1D9E0),
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: const BorderSide(
                      color: primaryLight,
                      width: 2,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 28),
              if (_filteredAddresses.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 50),
                  child: Center(
                    child: Text(
                      'No saved addresses found',
                      style: TextStyle(color: secondaryText),
                    ),
                  ),
                ),
              ..._filteredAddresses.map(
                    (address) => Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: _addressCard(address),
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                'NEARBY VIEW',
                style: TextStyle(
                  color: Color(0xFF6E7881),
                  fontSize: 13,
                  letterSpacing: 1,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 12),
              _nearbyView(),
            ],
          ),
        ),
      ),
      bottomNavigationBar: _bottomNavigation(),
    );
  }

  Widget _addressCard(SavedAddress address) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white.withAlpha(230),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFFE0E8ED),
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0D000000),
            blurRadius: 20,
            offset: Offset(0, 4),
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
                  color: primaryLight.withAlpha(26),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  address.icon,
                  color: primaryLight,
                  size: 24,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      address.title,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: textColor,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      address.address,
                      style: const TextStyle(
                        fontSize: 15,
                        color: secondaryText,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          const Divider(
            color: Color(0xFFE4E9EE),
            height: 1,
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Flexible(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF0F4F9),
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.near_me,
                        size: 15,
                        color: primary,
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          address.distance,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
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
                icon: const Icon(
                  Icons.edit_outlined,
                  color: primary,
                ),
                onPressed: () => _openAddressForm(
                  address: address,
                ),
              ),
              IconButton(
                tooltip: 'Delete address',
                icon: const Icon(
                  Icons.delete_outline,
                  color: error,
                ),
                onPressed: () => _deleteAddress(address),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _nearbyView() {
    return Container(
      height: 192,
      decoration: BoxDecoration(
        color: const Color(0xFFE4E9EE),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFFE0E8ED),
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.network(
              mapImage,
              fit: BoxFit.cover,
              color: Colors.white.withAlpha(115),
              colorBlendMode: BlendMode.lighten,
              errorBuilder: (_, __, ___) {
                return const ColoredBox(
                  color: Color(0xFFE4E9EE),
                  child: Center(
                    child: Icon(
                      Icons.map_outlined,
                      color: primary,
                      size: 52,
                    ),
                  ),
                );
              },
            ),
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                  colors: [
                    Color(0xDDFFFFFF),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
            Center(
              child: Material(
                color: Colors.white.withAlpha(235),
                borderRadius: BorderRadius.circular(40),
                elevation: 4,
                child: InkWell(
                  borderRadius: BorderRadius.circular(40),

                  onTap: () async {
                    final result = await Navigator.push<Map<String, String>>(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const ConfirmLocationScreen(),
                      ),
                    );

                    if (!mounted || result == null) return;

                    setState(() {
                      _addresses.add(
                        SavedAddress(
                          title: result['label'] ?? 'Other',
                          address: [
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
                  },

                  child: const Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: 22,
                      vertical: 13,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.map_outlined,
                          color: primaryLight,
                        ),
                        SizedBox(width: 10),
                        Flexible(
                          child: Text(
                            'Open Interactive Map',
                            style: TextStyle(
                              color: textColor,
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _bottomNavigation() {
    const items = [
      (Icons.auto_stories_outlined, 'Library'),
      (Icons.receipt_long_outlined, 'Rentals'),
      (Icons.bookmark_outline, 'Saved'),
      (Icons.person, 'Account'),
    ];

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(12),
        ),
        boxShadow: [
          BoxShadow(
            color: Color(0x16000000),
            blurRadius: 12,
            offset: Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            vertical: 8,
            horizontal: 4,
          ),
          child: Row(
            children: List.generate(items.length, (index) {
              final selected = _selectedTab == index;

              return Expanded(
                child: InkWell(
                  onTap: () {
                    setState(() {
                      _selectedTab = index;
                    });
                    if (index != 3) {
                      _showMessage(
                        '${items[index].$2} navigation not connected',
                      );
                    }
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: selected
                          ? primaryLight.withAlpha(75)
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(30),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          items[index].$1,
                          color: selected
                              ? primary
                              : secondaryText,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          items[index].$2,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: selected
                                ? FontWeight.bold
                                : FontWeight.w500,
                            color: selected
                                ? primary
                                : secondaryText,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}

class SavedAddress {
  String title;
  String address;
  String distance;
  IconData icon;

  SavedAddress({
    required this.title,
    required this.address,
    required this.distance,
    required this.icon,
  });
}
