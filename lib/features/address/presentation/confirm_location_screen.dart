import 'package:flutter/material.dart';
import '../../../core/constants/app_network_images.dart';
import '../../../core/navigation/app_navigator.dart';
import '../../../core/utils/context_extensions.dart';
import 'widgets/address_form_field.dart';
import 'widgets/address_label_selector.dart';
import 'widgets/confirm_location_header.dart';
import 'widgets/confirm_location_map.dart';
import 'widgets/confirm_location_top_bar.dart';
import 'widgets/location_search_bar.dart';
import 'widgets/map_circle_button.dart';
import 'widgets/save_address_button.dart';

class ConfirmLocationScreen extends StatefulWidget {
  const ConfirmLocationScreen({super.key});

  @override
  State<ConfirmLocationScreen> createState() => _ConfirmLocationScreenState();
}

class _ConfirmLocationScreenState extends State<ConfirmLocationScreen> {
  static const String mapImage = AppNetworkImages.mapConfirmLocation;

  final _formKey = GlobalKey<FormState>();

  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _flatController = TextEditingController();
  final TextEditingController _floorController = TextEditingController();
  final TextEditingController _landmarkController = TextEditingController();

  String selectedLabel = 'Home';
  String selectedAddress = '452 East 57th Street, Manhattan, NY';

  bool _satelliteView = false;

  @override
  void dispose() {
    _searchController.dispose();
    _flatController.dispose();
    _floorController.dispose();
    _landmarkController.dispose();
    super.dispose();
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
      );
  }

  void _saveAddress() {
    if (!_formKey.currentState!.validate()) return;

    final result = <String, String>{
      'label': selectedLabel,
      'address': selectedAddress,
      'flat': _flatController.text.trim(),
      'floor': _floorController.text.trim(),
      'landmark': _landmarkController.text.trim(),
    };

    AppNavigator.pop(context, result);
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.sizeOf(context).height;

    final colors = context.colors;

    return Scaffold(
      backgroundColor: context.theme.scaffoldBackgroundColor,
      resizeToAvoidBottomInset: false,
      body: SafeArea(
        child: Stack(
          children: [
            ConfirmLocationMap(mapImage: mapImage),
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: ConfirmLocationTopBar(
                onBack: () => AppNavigator.maybePop(context),
                onAddLocation: () =>
                    _showMessage('Select a location on the map'),
              ),
            ),
            Positioned(
              top: 80,
              left: 20,
              right: 20,
              child: LocationSearchBar(
                controller: _searchController,
                onSubmitted: (value) {
                  if (value.trim().isNotEmpty) {
                    setState(() {
                      selectedAddress = value.trim();
                    });
                  }
                },
              ),
            ),
            Positioned(
              right: 20,
              top: screenHeight * 0.30,
              child: Column(
                children: [
                  MapCircleButton(
                    icon: Icons.my_location,
                    onTap: () =>
                        _showMessage('Live location requires GPS integration'),
                    size: 50,
                  ),
                  const SizedBox(height: 14),
                  MapCircleButton(
                    icon: Icons.layers_outlined,
                    onTap: () {
                      setState(() {
                        _satelliteView = !_satelliteView;
                      });
                      _showMessage(
                        'Map layer preview: '
                        '${_satelliteView ? "Satellite" : "Standard"}',
                      );
                    },
                    size: 50,
                  ),
                ],
              ),
            ),
            DraggableScrollableSheet(
              initialChildSize: 0.48,
              minChildSize: 0.14,
              maxChildSize: 0.83,
              snap: true,
              snapSizes: const [0.14, 0.48, 0.83],
              builder: (context, scrollController) {
                return Container(
                  decoration: BoxDecoration(
                    color: colors.surface,
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(32),
                    ),
                    border: Border.all(
                      color: colors.outlineVariant.withValues(alpha: 0.3),
                    ),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x18000000),
                        blurRadius: 30,
                        offset: Offset(0, -8),
                      ),
                    ],
                  ),
                  child: ListView(
                    controller: scrollController,
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
                    children: [
                      Center(
                        child: Container(
                          width: 48,
                          height: 6,
                          decoration: BoxDecoration(
                            color: colors.outlineVariant.withValues(alpha: 0.4),
                            borderRadius: BorderRadius.circular(20),
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      ConfirmLocationHeader(address: selectedAddress),
                      const SizedBox(height: 24),
                      AddressLabelSelector(
                        selectedLabel: selectedLabel,
                        onLabelSelected: (label) {
                          setState(() {
                            selectedLabel = label;
                          });
                        },
                      ),
                      const SizedBox(height: 24),
                      Form(
                        key: _formKey,
                        child: Column(
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: AddressFormField(
                                    label: 'Flat / Building',
                                    hint: 'e.g. 12A',
                                    controller: _flatController,
                                    requiredField: true,
                                  ),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: AddressFormField(
                                    label: 'Floor (Optional)',
                                    hint: 'e.g. 4th',
                                    controller: _floorController,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            AddressFormField(
                              label: 'Landmark',
                              hint: 'e.g. Near Central Park West',
                              controller: _landmarkController,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                      SaveAddressButton(onTap: _saveAddress),
                    ],
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
