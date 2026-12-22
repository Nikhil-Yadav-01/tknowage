import 'package:flutter/material.dart';

import '../../../../core/utils/context_extensions.dart';
import '../../../address/domain/models/saved_address.dart';
import 'checkout_address_selector.dart';

/// Stage 1 of the single-page Checkout flow: contact info and address selection.
class CheckoutAddressStage extends StatelessWidget {
  final GlobalKey<FormState> formKey;
  final TextEditingController nameController;
  final TextEditingController mobileController;
  final List<SavedAddress> addresses;
  final SavedAddress? selectedAddress;
  final ValueChanged<SavedAddress> onAddressSelected;
  final VoidCallback onAddNewAddress;

  const CheckoutAddressStage({
    super.key,
    required this.formKey,
    required this.nameController,
    required this.mobileController,
    required this.addresses,
    required this.selectedAddress,
    required this.onAddressSelected,
    required this.onAddNewAddress,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Form(
      key: formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Delivery Details',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: colors.onSurface,
            ),
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: nameController,
            decoration: const InputDecoration(
              labelText: 'Full Name',
              border: OutlineInputBorder(),
            ),
            validator: (v) =>
                v == null || v.trim().isEmpty ? 'Enter your name' : null,
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: mobileController,
            keyboardType: TextInputType.phone,
            decoration: const InputDecoration(
              labelText: 'Mobile Number',
              border: OutlineInputBorder(),
            ),
            validator: (v) =>
                v == null || !RegExp(r'^\d{10}$').hasMatch(v.trim())
                    ? 'Enter 10-digit mobile number'
                    : null,
          ),
          const SizedBox(height: 20),
          CheckoutAddressSelector(
            addresses: addresses,
            selectedAddress: selectedAddress,
            onAddressSelected: onAddressSelected,
            onAddNewAddress: onAddNewAddress,
          ),
        ],
      ),
    );
  }
}
