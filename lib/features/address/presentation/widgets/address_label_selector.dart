import 'package:flutter/material.dart';
import '../../../../core/utils/context_extensions.dart';
import 'address_label_chip.dart';

class AddressLabelSelector extends StatelessWidget {
  final String selectedLabel;
  final Function(String) onLabelSelected;

  const AddressLabelSelector({
    super.key,
    required this.selectedLabel,
    required this.onLabelSelected,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'SAVE AS',
          style: TextStyle(
            color: colors.outlineVariant,
            fontSize: 12,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.1,
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            AddressLabelChip(
              label: 'Home',
              icon: Icons.home_outlined,
              isSelected: selectedLabel == 'Home',
              onTap: () => onLabelSelected('Home'),
            ),
            AddressLabelChip(
              label: 'Work',
              icon: Icons.work_outline,
              isSelected: selectedLabel == 'Work',
              onTap: () => onLabelSelected('Work'),
            ),
            AddressLabelChip(
              label: 'Other',
              icon: Icons.edit_location_alt_outlined,
              isSelected: selectedLabel == 'Other',
              onTap: () => onLabelSelected('Other'),
            ),
          ],
        ),
      ],
    );
  }
}
