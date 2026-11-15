import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../core/utils/context_extensions.dart';

class PassportFormSection extends StatelessWidget {
  final TextEditingController passportController;
  final DateTime? issueDate;
  final DateTime? expiryDate;
  final VoidCallback onPickIssueDate;
  final VoidCallback onPickExpiryDate;

  const PassportFormSection({
    super.key,
    required this.passportController,
    required this.issueDate,
    required this.expiryDate,
    required this.onPickIssueDate,
    required this.onPickExpiryDate,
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
          'Passport Number',
          style: TextStyle(
            color: colors.onSurfaceVariant,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: passportController,
          textCapitalization: TextCapitalization.characters,
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp('[A-Za-z0-9]')),
            LengthLimitingTextInputFormatter(15),
          ],
          decoration: _inputDecoration(context, 'e.g. A1234567'),
          validator: (value) {
            if (value == null || value.trim().isEmpty) {
              return 'Enter passport number';
            }
            if (value.trim().length < 6) {
              return 'Enter a valid passport number';
            }
            return null;
          },
        ),
        const SizedBox(height: 22),
        Row(
          children: [
            Expanded(
              child: _dateField(
                context,
                'Date of Issue',
                issueDate,
                onPickIssueDate,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: _dateField(
                context,
                'Date of Expiry',
                expiryDate,
                onPickExpiryDate,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _dateField(
    BuildContext context,
    String title,
    DateTime? value,
    VoidCallback onTap,
  ) {
    final colors = context.colors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            color: colors.onSurfaceVariant,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            height: 52,
            padding: const EdgeInsets.symmetric(horizontal: 10),
            decoration: BoxDecoration(
              color: colors.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: colors.outlineVariant),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    _formatDate(value),
                    style: TextStyle(
                      color: value == null
                          ? colors.outlineVariant
                          : colors.onSurface,
                      fontSize: 12,
                    ),
                  ),
                ),
                Icon(
                  Icons.calendar_month_outlined,
                  size: 18,
                  color: colors.primary,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  InputDecoration _inputDecoration(BuildContext context, String hint) {
    final colors = context.colors;

    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(color: colors.outlineVariant),
      filled: true,
      fillColor: colors.surface,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: colors.outlineVariant),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: colors.outlineVariant),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: colors.primaryContainer, width: 2),
      ),
    );
  }
}
