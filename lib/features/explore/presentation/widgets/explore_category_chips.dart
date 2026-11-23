import 'package:flutter/material.dart';
import '../../../../shared/presentation/components/app_choice_chip.dart';

class ExploreCategoryChips extends StatelessWidget {
  final List<String> categories;
  final String selectedCategory;
  final ValueChanged<String> onCategorySelected;

  const ExploreCategoryChips({
    super.key,
    required this.categories,
    required this.selectedCategory,
    required this.onCategorySelected,
  });

  @override
  Widget build(BuildContext context) {
    if (categories.isEmpty) return const SizedBox.shrink();

    return AppChipBar<String>(
      items: categories,
      selectedItem: selectedCategory,
      labelBuilder: (c) => c,
      onSelected: onCategorySelected,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      spacing: 10,
      height: 48,
    );
  }
}
