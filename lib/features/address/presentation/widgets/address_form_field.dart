import 'package:flutter/material.dart';
import '../../../../core/utils/context_extensions.dart';

class AddressFormField extends StatelessWidget {
  final String label;
  final String hint;
  final TextEditingController controller;
  final bool requiredField;

  const AddressFormField({
    super.key,
    required this.label,
    required this.hint,
    required this.controller,
    this.requiredField = false,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final secondaryText = colors.onSurfaceVariant;
    final outline = colors.outlineVariant;
    final inputBackground = colors.surfaceContainerLow;
    final primary = colors.primary;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            color: secondaryText,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 7),
        TextFormField(
          controller: controller,
          style: TextStyle(color: colors.onSurface),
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
            hintStyle: TextStyle(color: outline, fontSize: 13),
            filled: true,
            fillColor: inputBackground,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 14,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: outline.withAlpha(100)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: outline.withAlpha(100)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: primary, width: 1.5),
            ),
          ),
        ),
      ],
    );
  }
}
