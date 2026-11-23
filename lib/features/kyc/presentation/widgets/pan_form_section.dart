import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../core/utils/context_extensions.dart';

class PanFormSection extends StatelessWidget {
  final TextEditingController panController;
  final TextEditingController nameController;
  final DateTime? dateOfBirth;
  final VoidCallback onPickDateOfBirth;

  const PanFormSection({
    super.key,
    required this.panController,
    required this.nameController,
    required this.dateOfBirth,
    required this.onPickDateOfBirth,
  });

  String _formatDate(DateTime? date) {
    if (date == null) return 'Select date';
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    return '$day/$month/${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Full Name (as per PAN Card)',
          style: TextStyle(
            color: colors.onSurfaceVariant,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: nameController,
          textCapitalization: TextCapitalization.words,
          decoration: InputDecoration(
            hintText: 'e.g. John Doe',
            prefixIcon: const Icon(Icons.person_outline),
            filled: true,
            fillColor: colors.surfaceContainer,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: colors.outlineVariant.withAlpha(80)),
            ),
          ),
          validator: (v) {
            if (v == null || v.trim().isEmpty) {
              return 'Enter full name as printed on PAN';
            }
            return null;
          },
        ),
        const SizedBox(height: 20),
        Text(
          'Permanent Account Number (PAN)',
          style: TextStyle(
            color: colors.onSurfaceVariant,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: panController,
          textCapitalization: TextCapitalization.characters,
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp(r'[A-Za-z0-9]')),
            LengthLimitingTextInputFormatter(10),
          ],
          decoration: InputDecoration(
            hintText: 'e.g. ABCDE1234F',
            prefixIcon: const Icon(Icons.credit_card_outlined),
            filled: true,
            fillColor: colors.surfaceContainer,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: colors.outlineVariant.withAlpha(80)),
            ),
          ),
          validator: (v) {
            if (v == null || v.trim().isEmpty) {
              return 'Enter your 10-character PAN';
            }
            final sanitized = v.trim().toUpperCase();
            final panRegex = RegExp(r'^[A-Z]{5}[0-9]{4}[A-Z]{1}$');
            if (!panRegex.hasMatch(sanitized)) {
              return 'Enter a valid 10-character PAN (e.g. ABCDE1234F)';
            }
            return null;
          },
        ),
        const SizedBox(height: 20),
        Text(
          'Date of Birth',
          style: TextStyle(
            color: colors.onSurfaceVariant,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        InkWell(
          onTap: onPickDateOfBirth,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: colors.surfaceContainer,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: colors.outlineVariant.withAlpha(80),
              ),
            ),
            child: Row(
              children: [
                Icon(Icons.calendar_today_outlined, size: 20, color: colors.primary),
                const SizedBox(width: 12),
                Text(
                  _formatDate(dateOfBirth),
                  style: TextStyle(
                    color: dateOfBirth != null
                        ? colors.onSurface
                        : colors.onSurfaceVariant,
                    fontSize: 14,
                  ),
                ),
                const Spacer(),
                Icon(Icons.arrow_drop_down, color: colors.onSurfaceVariant),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
