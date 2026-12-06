import 'package:flutter/material.dart';
import '../../../../core/utils/context_extensions.dart';
import '../../domain/models/saved_address.dart';

class AddressFormSheet extends StatefulWidget {
  final SavedAddress? address;
  final void Function(SavedAddress structuredAddress) onSave;

  const AddressFormSheet({super.key, this.address, required this.onSave});

  @override
  State<AddressFormSheet> createState() => _AddressFormSheetState();
}

class _AddressFormSheetState extends State<AddressFormSheet> {
  late final TextEditingController _line1Controller;
  late final TextEditingController _line2Controller;
  late final TextEditingController _cityController;
  late final TextEditingController _stateController;
  late final TextEditingController _postalCodeController;
  late final TextEditingController _countryController;
  late bool _isDefault;
  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    final existing = widget.address;
    _line1Controller = TextEditingController(
      text: existing?.addressLine1?.trim().isNotEmpty == true
          ? existing!.addressLine1
          : (existing?.address ?? ''),
    );
    _line2Controller =
        TextEditingController(text: existing?.addressLine2 ?? '');
    _cityController = TextEditingController(text: existing?.city ?? '');
    _stateController = TextEditingController(text: existing?.state ?? '');
    _postalCodeController =
        TextEditingController(text: existing?.postalCode ?? '');
    _countryController = TextEditingController(
      text: existing?.country?.trim().isNotEmpty == true
          ? existing!.country
          : 'India',
    );
    _isDefault = existing?.isDefault ?? false;
  }

  @override
  void dispose() {
    _line1Controller.dispose();
    _line2Controller.dispose();
    _cityController.dispose();
    _stateController.dispose();
    _postalCodeController.dispose();
    _countryController.dispose();
    super.dispose();
  }

  Widget _buildField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    required ColorScheme colors,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      style: TextStyle(color: colors.onSurface),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(color: colors.onSurfaceVariant),
        prefixIcon: Icon(icon, color: colors.primary),
        filled: true,
        fillColor: colors.surfaceContainerLow,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
      ),
      validator: validator,
    );
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    final line1 = _line1Controller.text.trim();
    final line2 = _line2Controller.text.trim();
    final city = _cityController.text.trim();
    final stateName = _stateController.text.trim();
    final postalCode = _postalCodeController.text.trim();
    final country = _countryController.text.trim();
    final formatted = [line1, line2, city, stateName, postalCode, country]
        .where((part) => part.isNotEmpty)
        .join(', ');
    final existing = widget.address;
    widget.onSave(
      SavedAddress(
        id: existing?.id ?? '',
        title: line1,
        address: formatted,
        distance: existing?.distance ?? 'Distance unavailable',
        isDefault: _isDefault,
        addressLine1: line1,
        addressLine2: line2.isNotEmpty ? line2 : null,
        city: city.isNotEmpty ? city : null,
        state: stateName.isNotEmpty ? stateName : null,
        postalCode: postalCode.isNotEmpty ? postalCode : null,
        country: country.isNotEmpty ? country : null,
        latitude: existing?.latitude,
        longitude: existing?.longitude,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final isEditing = widget.address != null;

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: Container(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 44,
                      height: 5,
                      decoration: BoxDecoration(
                        color: colors.outlineVariant,
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    isEditing ? 'Edit Address' : 'Add New Address',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: colors.onSurface,
                    ),
                  ),
                  const SizedBox(height: 18),
                  _buildField(
                    controller: _line1Controller,
                    label: 'Address Line 1',
                    icon: Icons.location_on_outlined,
                    colors: colors,
                    validator: (v) => v == null || v.trim().isEmpty
                        ? 'Enter street, flat, or house details'
                        : null,
                  ),
                  const SizedBox(height: 12),
                  _buildField(
                    controller: _line2Controller,
                    label: 'Address Line 2 (Optional)',
                    icon: Icons.apartment_outlined,
                    colors: colors,
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _buildField(
                          controller: _cityController,
                          label: 'City',
                          icon: Icons.location_city_outlined,
                          colors: colors,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildField(
                          controller: _postalCodeController,
                          label: 'Postal Code',
                          icon: Icons.pin_drop_outlined,
                          colors: colors,
                          keyboardType: TextInputType.number,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _buildField(
                          controller: _stateController,
                          label: 'State',
                          icon: Icons.map_outlined,
                          colors: colors,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildField(
                          controller: _countryController,
                          label: 'Country',
                          icon: Icons.public_outlined,
                          colors: colors,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Material(
                    type: MaterialType.transparency,
                    child: SwitchListTile.adaptive(
                      contentPadding: EdgeInsets.zero,
                      title: Text(
                        'Set as default address',
                        style: TextStyle(
                          color: colors.onSurface,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      value: _isDefault,
                      onChanged: (value) => setState(() => _isDefault = value),
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      onPressed: _submit,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: colors.primary,
                        foregroundColor: colors.onPrimary,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(
                        isEditing ? 'Save Changes' : 'Add Address',
                        style: const TextStyle(fontWeight: FontWeight.bold),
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
  }
}
