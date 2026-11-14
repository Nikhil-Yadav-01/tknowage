
import 'package:flutter/material.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_network_images.dart';

class ConfirmLocationScreen extends StatefulWidget {
  const ConfirmLocationScreen({super.key});

  @override
  State<ConfirmLocationScreen> createState() =>
      _ConfirmLocationScreenState();
}

class _ConfirmLocationScreenState
    extends State<ConfirmLocationScreen> {
  static const Color primary = AppColors.primary;
  static const Color primaryLight = AppColors.primaryLight;
  static const Color background = AppColors.backgroundLight;
  static const Color textColor = AppColors.darkText;
  static const Color secondaryText = AppColors.bodyText;
  static const Color outline = AppColors.outlineVariant;
  static const Color inputBackground = AppColors.surfaceContainerLow;

  static const String mapImage = AppNetworkImages.mapConfirmLocation;

  final _formKey = GlobalKey<FormState>();

  final TextEditingController _searchController =
  TextEditingController();
  final TextEditingController _flatController =
  TextEditingController();
  final TextEditingController _floorController =
  TextEditingController();
  final TextEditingController _landmarkController =
  TextEditingController();

  String selectedLabel = 'Home';
  String selectedAddress =
      '452 East 57th Street, Manhattan, NY';

  final bool _sheetExpanded = true;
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
        SnackBar(
          content: Text(message),
          behavior: SnackBarBehavior.floating,
        ),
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

    Navigator.pop(context, result);
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.sizeOf(context).height;

    return Scaffold(
      backgroundColor: background,
      resizeToAvoidBottomInset: false,
      body: SafeArea(
        child: Stack(
          children: [
            // MAP BACKGROUND
            Positioned.fill(
              child: Image.network(
                mapImage,
                fit: BoxFit.cover,
                color: Colors.white.withAlpha(35),
                colorBlendMode: BlendMode.lighten,
                errorBuilder: (_, _, _) {
                  return const ColoredBox(
                    color: Color(0xFFE4E9EE),
                    child: Center(
                      child: Icon(
                        Icons.map_outlined,
                        color: primary,
                        size: 80,
                      ),
                    ),
                  );
                },
              ),
            ),

            // CENTER LOCATION PIN
            Center(
              child: Transform.translate(
                offset: const Offset(0, -90),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(13),
                      decoration: BoxDecoration(
                        color: primary,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Colors.white,
                          width: 4,
                        ),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x4400658E),
                            blurRadius: 16,
                            offset: Offset(0, 7),
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.location_on,
                        size: 30,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      width: 9,
                      height: 5,
                      decoration: BoxDecoration(
                        color: primary.withAlpha(90),
                        borderRadius: BorderRadius.circular(50),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // TOP BAR
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: Container(
                height: 64,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                ),
                decoration: BoxDecoration(
                  color: background.withAlpha(235),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x12000000),
                      blurRadius: 12,
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    _circleButton(
                      Icons.arrow_back,
                          () => Navigator.maybePop(context),
                    ),
                    const SizedBox(width: 14),
                    const Expanded(
                      child: Text(
                        'Saved Addresses',
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: primary,
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    _circleButton(
                      Icons.add_location_alt_outlined,
                          () {
                        _showMessage(
                          'Select a location on the map',
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),

            // SEARCH BAR
            Positioned(
              top: 80,
              left: 20,
              right: 20,
              child: Container(
                decoration: BoxDecoration(
                  color: Colors.white.withAlpha(245),
                  borderRadius: BorderRadius.circular(30),
                  border: Border.all(
                    color: outline.withAlpha(70),
                  ),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x16000000),
                      blurRadius: 12,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                child: TextField(
                  controller: _searchController,
                  textInputAction: TextInputAction.search,
                  onSubmitted: (value) {
                    if (value.trim().isNotEmpty) {
                      setState(() {
                        selectedAddress = value.trim();
                      });
                    }
                  },
                  decoration: const InputDecoration(
                    hintText: 'Search for area, street name...',
                    prefixIcon: Icon(
                      Icons.search,
                      color: primary,
                    ),
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    disabledBorder: InputBorder.none,
                    errorBorder: InputBorder.none,
                    filled: false,
                    contentPadding: EdgeInsets.symmetric(
                      vertical: 15,
                    ),
                  ),
                ),
              ),
            ),

            // MAP ACTION BUTTONS
            Positioned(
              right: 20,
              top: screenHeight * 0.30,
              child: Column(
                children: [
                  _circleButton(
                    Icons.my_location,
                        () {
                      _showMessage(
                        'Live location requires GPS integration',
                      );
                    },
                    size: 50,
                  ),
                  const SizedBox(height: 14),
                  _circleButton(
                    Icons.layers_outlined,
                        () {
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

            // DRAGGABLE DETAILS PANEL
            DraggableScrollableSheet(
              initialChildSize: 0.48,
              minChildSize: 0.14,
              maxChildSize: 0.83,
              snap: true,
              snapSizes: const [0.14, 0.48, 0.83],
              builder: (context, scrollController) {
                return Container(
                  decoration: BoxDecoration(
                    color: Colors.white.withAlpha(250),
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(32),
                    ),
                    border: Border.all(
                      color: Colors.white.withAlpha(180),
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
                    padding: const EdgeInsets.fromLTRB(
                      20, 12, 20, 32,
                    ),
                    children: [
                      Center(
                        child: Container(
                          width: 48,
                          height: 6,
                          decoration: BoxDecoration(
                            color: outline.withAlpha(110),
                            borderRadius:
                            BorderRadius.circular(20),
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),

                      // CONFIRM LOCATION
                      Row(
                        crossAxisAlignment:
                        CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: primaryLight.withAlpha(50),
                              borderRadius:
                              BorderRadius.circular(12),
                            ),
                            child: const Icon(
                              Icons.location_on,
                              color: primary,
                              size: 24,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment:
                              CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Confirm Location',
                                  style: TextStyle(
                                    color: textColor,
                                    fontSize: 23,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 5),
                                Text(
                                  selectedAddress,
                                  style: const TextStyle(
                                    color: secondaryText,
                                    fontSize: 14,
                                    height: 1.5,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 24),
                      const Text(
                        'SAVE AS',
                        style: TextStyle(
                          color: outline,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.1,
                        ),
                      ),
                      const SizedBox(height: 12),

                      // LABEL CHIPS
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: [
                          _labelChip('Home', Icons.home_outlined),
                          _labelChip('Work', Icons.work_outline),
                          _labelChip(
                            'Other',
                            Icons.edit_location_alt_outlined,
                          ),
                        ],
                      ),

                      const SizedBox(height: 24),

                      // ADDRESS FIELDS
                      Form(
                        key: _formKey,
                        child: Column(
                          children: [
                            Row(
                              crossAxisAlignment:
                              CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: _formField(
                                    label: 'Flat / Building',
                                    hint: 'e.g. 12A',
                                    controller: _flatController,
                                    requiredField: true,
                                  ),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: _formField(
                                    label: 'Floor (Optional)',
                                    hint: 'e.g. 4th',
                                    controller: _floorController,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            _formField(
                              label: 'Landmark',
                              hint: 'e.g. Near Central Park West',
                              controller: _landmarkController,
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 24),

                      // SAVE BUTTON
                      SizedBox(
                        width: double.infinity,
                        height: 56,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [
                                primary,
                                primaryLight,
                              ],
                            ),
                            borderRadius:
                            BorderRadius.circular(16),
                            boxShadow: const [
                              BoxShadow(
                                color: Color(0x4400658E),
                                blurRadius: 18,
                                offset: Offset(0, 7),
                              ),
                            ],
                          ),
                          child: Material(
                            color: Colors.transparent,
                            child: InkWell(
                              borderRadius:
                              BorderRadius.circular(16),
                              onTap: _saveAddress,
                              child: const Center(
                                child: Text(
                                  'Save Address',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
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

  Widget _circleButton(
      IconData icon,
      VoidCallback onTap, {
        double size = 42,
      }) {
    return Material(
      color: Colors.white.withAlpha(240),
      shape: const CircleBorder(),
      elevation: 3,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: size,
          height: size,
          child: Icon(
            icon,
            color: primary,
            size: 24,
          ),
        ),
      ),
    );
  }

  Widget _labelChip(String label, IconData icon) {
    final selected = selectedLabel == label;

    return InkWell(
      borderRadius: BorderRadius.circular(30),
      onTap: () {
        setState(() {
          selectedLabel = label;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: 15,
          vertical: 11,
        ),
        decoration: BoxDecoration(
          color: selected
              ? primary
              : const Color(0xFFEAEEF4),
          borderRadius: BorderRadius.circular(30),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 18,
              color: selected
                  ? Colors.white
                  : secondaryText,
            ),
            const SizedBox(width: 7),
            Text(
              label,
              style: TextStyle(
                color: selected
                    ? Colors.white
                    : secondaryText,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _formField({
    required String label,
    required String hint,
    required TextEditingController controller,
    bool requiredField = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: secondaryText,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 7),
        TextFormField(
          controller: controller,
          validator: requiredField
              ? (value) {
            if (value == null || value.trim().isEmpty) {
              return 'Required';
            }
            return null;
          }
              : null,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(
              color: outline,
              fontSize: 13,
            ),
            filled: true,
            fillColor: inputBackground,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 14,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: outline.withAlpha(100),
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(
                color: outline.withAlpha(100),
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(
                color: primary,
                width: 1.5,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
